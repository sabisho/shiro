# `shiro` — Architecture & Implementation Plan

> **Scope:** Cross-platform native desktop manga reader (Linux, macOS, Windows) written in BloodLang on Blood's official GPU-rendered `pkg/ui` framework, implementing the locked **Quiet Gallery, Floating Glass** design system ([DESIGN.md](DESIGN.md)), product truth ([PRODUCT.md](PRODUCT.md)), and agent rules ([AGENTS.md](AGENTS.md)).
> **Toolchain:** Blood `0.0.24` via `flake.nix` (`nix develop -c blood`).
> **Precedence:** On any UI, glass, theme, breakpoint, or motion detail, [DESIGN.md](DESIGN.md) is the single source of truth.

---

## 1. System Architecture

`shiro` separates pure deterministic domain logic (headless-testable with zero GPU or filesystem needed), async I/O & decode workers (`std.tasks.PoolTasks`), local persistence (`pkg/bsqlite`), and the GPU-rendered `pkg/ui` shell with explicit ownership of `ui.Window` texture handles.

```mermaid
flowchart TD
    subgraph UI["UI Thread (pkg/ui + ui.Session / ui.Window)"]
        Loop["app/loop.blood<br/>Event loop & texture lifecycle"]
        Theme["theme/*<br/>ThemePalette & Style builders"]
        Views["views/*<br/>Library, Detail, Reader,<br/>Quick Switcher, Settings"]
        TexCache["render/tex_cache.blood<br/>GPU ImageId LRU + budgets"]
    end

    subgraph Core["Pure State & Domain (Headless Testable)"]
        State["app/state.blood<br/>AppState, Route, Msg"]
        Update["app/update.blood<br/>Pure reducer + Cmds"]
        Keymap["input/keymap.blood<br/>Vim-first action routing"]
        Layout["reader/spread.blood<br/>RTL/LTR, Spread & Webtoon math"]
        Sort["library/sort.blood<br/>Natural CJK/numeric sort"]
    end

    subgraph Workers["Background Workers (std.tasks.PoolTasks)"]
        Scanner["library/scanner.blood<br/>pkg/walk + pkg/xml ComicInfo"]
        Decoder["media/decoder.blood<br/>pkg/zip + pkg/image + thumbs"]
        Prefetch["reader/prefetch.blood<br/>Sliding window decode queue"]
    end

    subgraph Storage["Local Persistence (Offline Only)"]
        DB["store/db.blood<br/>pkg/bsqlite WAL index"]
        DiskCache["store/thumbs.blood<br/>Cover/thumb disk cache"]
        FS["User Manga Folders<br/>CBZ / ZIP / Image dirs"]
    end

    Loop --> Views
    Loop --> Update
    Views --> Theme
    Views --> Keymap
    Update --> State
    State --> Layout
    State --> Sort
    Loop <--> TexCache
    Update -->|"bounded Channel"| Scanner
    Update -->|"priority Channel"| Prefetch
    Prefetch --> Decoder
    Scanner --> FS
    Scanner --> DB
    Decoder --> FS
    Decoder --> DiskCache
    Decoder -->|"decoded RGBA"| Loop
    Update <--> DB
```

### Key Architectural Decisions (Source-Verified Against Blood `pkg/ui`)

1. **Direct `ui.Window` loop instead of opaque `ui.app.run`:**
   - GPU texture lifecycle requires `mut sh: ui.Window` directly (`Window.upload_image`, `Window.replace_image`, `Window.release_image`).
   - Using `ui.Window.open` + `ui.Session<Msg>` (or `ui.app.Runner` exposing `WindowSlot.sh: ui.Window` and `Shell.fd` wakes) keeps full texture LRU control on the UI thread with zero main-thread blocking.
2. **In-app smoked-glass folder picker (cross-platform):**
   - `ui.desktop` file dialogs return `Unsupported` on Linux.
   - Define a small `FolderPicker` abstraction: native dialog via `ui.desktop` where supported (macOS/Windows) **plus** a built-in keyboard-navigable smoked-glass directory browser backed by `std.sys.Fs.list` (works identically on Linux, macOS, and Windows with zero GTK/zenity dependency).
3. **Cross-platform Liquid Glass contract (`DESIGN.md` → Colors → Unified Glass Token Matrix):**
   - `ui.Glass.Surface`, `ui.Glass.Pill`, `ui.GlassRim`, `ui.Gradient` (**strictly axis-aligned** `vertical: bool`, not diagonal), and `ui.CornerShape.Squircle`/`.Capsule` run natively.
   - **Overlay rules:** always pass **`blocks_input: false`** on non-modal `overlay: true` surfaces (defaults to `true`). Keep **simultaneous frosted overlays `<= 8`** (`MAX_FROSTED = 8` in `mac/metal_mac.m:103`; our max is 5).
   - **Platform blur parity:** macOS Metal blurs `QUAD_FROST`. Windows (`UI_CAP_GLASS` unset in `win/shell_win.c:3370`) and Linux (`linux/shaders.wgsl.inc` omits backdrop blur today) render tinted rim-lit glass cleanly — AA contrast holds **without** blur.
4. **`ui.tokens.Theme` binary enum caveat:**
   - `ui.tokens.Theme` is strictly `enum Theme { Dark, Light }`. Custom palettes (**Blood**, **Gruvbox**, **Tokyo Night**, **Pink Bliss**, and `.toml` themes) pair `ui.kit`'s **headless state machines** (`AccordionState`, `PopoverState`, `ToastQueue`, `SwitchPose`, `SwitchTrack`, `Odometer`, `ui.engine.rubber`) with `ThemePalette`-styled `ui.View` / `ui.Style` primitives (or `ThemeScopeStack` / `ui.Theme`).
5. **Native motion & refresh-rate independence:**
   - Strictly Blood's closed-form analytical `ui.motion` springs (`INSTANT`, `LEAD`, `TRAIL`, `SWIFT`, `SNAP`, `POP`, `GLIDE`, `MORPH`, `SETTLE`, `REFLOW`) — pure function of monotonic `t_ns` (identical physics at 60/120/144/240/360 Hz/VRR).
   - Wire Settings → Motion straight to `ui.Session.set_motion(mut s, pref)`. Never combine `View.spring` with `Style.animate` / `Style.transition` on the same node.
6. **Effect-isolated services:**
   - All filesystem, SQLite, clock, and thread pool effects stay behind Blood service boundaries (`std.sys.Fs`, `std.tasks.Tasks`, `ui.WindowHost`) so core reducers, natural sorting, spread pairing, `ComicInfo.xml` parsing, and theme contrast checks run deterministically under `blood test` using `MemFs`, `FakeShell`, `Window.headless`, and `OutlineText`.
7. **Optimal from day one (zero retrofit refactoring):**
   - Zero-allocation warm paths (`@budget(max_heap_allocs: 0)` where feasible, buffer reuse via `.clear()`, `Vec.with_capacity`, `std.mem.Arena` for scoped scratch).
   - Borrow / `view` by default; `move` / `std.mem.take` instead of `.clone()` in hot loops.
   - Never block the UI thread on disk I/O, archive decompression, image decoding, SQLite writes, or `pkg/kmeans`.
   - Virtualize 1,000+ series / 10,000+ chapters (`ui.VList` / visible row slice + 2 overscan rows) — never emit offscreen trees or opt 1,000+ idle tiles into `animate: true`.
   - Use compiled/prepared SQLite statements, indexed queries, and incremental `(mtime, size_bytes)` diff scans from the very first implementation.
   - Measure hot paths with `nix develop -c blood profile` / `blood bench` instead of guessing.

---

## 2. Official Blood Dependencies (`package.blood`)

| Package | Role in `shiro` | FFI / Notes |
|---|---|---|
| `ui` | GPU rendering (`Glass`, `GlassRim`, `frost`, `Gradient`, `Squircle`, `View`, `ImageId`, `ui.motion`) | `allow_ffi: true`, `allow_callbacks: ["blood_ui_live_relayout_cb"]` |
| `ui.app` | Optional `Runner` / `WindowSpec` helpers if reused for window chrome/wakes | `allow_ffi: true` |
| `ui.tokens` | Shared `Theme` (`.Dark \| .Light`), `ThemeSpec`, key vocabulary | Pure Blood |
| `bsqlite` | Local SQLite 3 database (library index, progress, collections, theme prefs) | Check `package.blood` caps/FFI during Phase 0 |
| `image` | Decode **strictly** PNG / JPEG / WebP / AVIF / JPEG-XL (`.jxl`) & cover thumbnail resize *(Phase 0 gate: verify exact codec coverage)* | Pure/FFI verified in Phase 0 |
| `zip` | Zero-copy/streaming CBZ & ZIP entry listing and decompression | Pure Blood |
| `xml` | Streaming read-only `ComicInfo.xml` parser | Pure Blood |
| `walk` | Fast recursive folder traversal (respects ignore rules) | Pure Blood |
| `fuzzy` | Instant scored fuzzy matching for search `/` and Quick Switcher `Ctrl+K` | Pure Blood |
| `cache` | Bounded LRU cache for decoded thumbnails and page metadata | Pure Blood |
| `motion` | Closed-form springs and preset tokens respecting `.Full`/`.Reduced`/`.Instant` | Pure Blood |
| `color` | Linear RGBA ↔ sRGB/Oklab contrast clamping for adaptive backdrops & TOML themes | Pure Blood |
| `toml` | Parse drop-in custom theme files from `~/.config/shiro/themes/*.toml` | Pure Blood |
| `kmeans` | Extract 2 dominant colors from series cover thumbnails for adaptive Series Detail gradients | Pure Blood |

---

## 3. Repository Layout

```text
bloody-read/
├── flake.nix                  # Blood 0.0.24 dev shell + buildBloodPackage
├── package.blood              # Package manifest & pinned official deps
├── package.lock               # Locked dependency revisions
├── AGENTS.md                  # Automatic agent rules & golden constraints
├── PRODUCT.md                 # Confirmed product truth
├── DESIGN.md                  # Design system v2 (tokens, glass, motion, layout)
├── ARCHITECTURE.md            # This file
├── .impeccable/               # design.json, surfaces/, mocks/shiro-preview.html, audit/
└── src/
    ├── main.blood             # Entry: provide Host/PoolTasks/WindowHost, boot loop
    ├── theme/
    │   ├── tokens.blood       # Single-source ThemePalette, radii, spacing, glass & preset tokens
    │   ├── presets.blood      # Blood (default), Gruvbox, Tokyo Night, Pink Bliss
    │   ├── toml_loader.blood  # Discover & parse ~/.config/shiro/themes/*.toml via pkg/toml
    │   ├── adaptive.blood     # pkg/kmeans + pkg/color dominant 2-color gradient extractor
    │   └── styles.blood       # Derived ui.Style helpers (Glass.Surface, Pill, Rim, Gradient, Squircle)
    ├── components/
    │   ├── button.blood       # Text CTA button (`primary_cta`)
    │   ├── icon_button.blood  # Circular icon buttons (`open_glass_circle`, `open_circle_ghost_btn`)
    │   ├── scrim.blood        # Shared full-viewport blocking scrim (`blocking_scrim`)
    │   ├── keycap.blood       # Monospace shortcut keycap chip (`keycap_chip`)
    │   ├── brand_mark.blood   # `shiro` emblem tile (`brand_mark`)
    │   ├── badge.blood        # Quiet corner unread counter (`unread_badge`)
    │   ├── progress_bar.blood # Clamped horizontal gradient progress bar (`progress_bar`)
    │   ├── switch.blood       # ThemePalette toggle switch (`ui.kit.REGULAR_SWITCH` geometry)
    │   ├── cover_frame.blood  # Shared 2:3/hero cover jacket (image or placeholder + badge)
    │   ├── cover_card.blood   # Borderless squircle 2:3 cover tile + unread badge + 2-line title
    │   ├── continue_card.blood# Compact horizontal Continue Reading card
    │   ├── banner.blood       # Dismissible inline warning banner (`warning_banner`)
    │   ├── empty_state.blood  # Centered empty state (`empty_state`)
    │   ├── hairline_row.blood # Flat 1pt hairline interactive list row (`open_hairline_row`)
    │   ├── pill_bar.blood     # Sliding `LEAD`/`TRAIL` `.glass-pill` bar (`open_sliding_pill_bar`)
    │   ├── toast.blood        # Top-anchored status toast (`toast_pill`, `ui.kit.ToastTone`)
    │   ├── modal.blood        # Modal & phone bottom-sheet shells (`open_modal_shell`)
    │   ├── confirm_modal.blood# Shared destructive/bulk confirmation dialog (`confirm_modal`)
    │   ├── help_modal.blood   # Keyboard shortcuts modal (`help_modal`)
    │   ├── popover_anchor.blood # Shared anchored popover clamping helper (`clamp_popover_anchor`)
    │   ├── select.blood       # Select trigger, anchored popover, phone sheet (`themed_select_*`)
    │   └── icons.blood        # Single-stroke vector icons (approved exception for Linux)
    ├── shell/
    │   ├── frame.blood        # 3-tier adaptive shell: >=1180 rail / 640–1179 drawer / <640 bottom dock
    │   └── command_palette.blood # Ctrl+K Command Palette modal overlay (pkg/fuzzy)
    ├── screens/
    │   ├── library.blood      # Continue Reading strip + virtualized cover grid + empty state
    │   ├── continue.blood     # Dedicated Continue Reading grid
    │   ├── collections.blood  # Flat hairline Collections & Folders browse view
    │   ├── detail.blood       # Series split/centered hero (adaptive backdrop) + flat hairline volume list
    │   ├── reader.blood       # Distraction-free canvas + auto-hiding split HUD + RTL mirrored scrubber
    │   └── settings.blood     # Persistent full-width pill bar (Appearance/Reader/Library/Shortcuts — no All)
    ├── platform/
    │   └── linux_portal.blood # Temporary XDG FileChooser portal shim until anomalyco/blood#171
    └── logic/
        ├── app/               # state, msg, workers, loop
        ├── input/             # keymap (single-source shortcuts + Vim-first routing)
        ├── store/             # db, queries, thumbs (bsqlite + disk thumb cache)
        ├── media/             # source, decoder, comic_info
        ├── library/           # sort, scanner
        ├── reader/            # spread, prefetch, viewport
        └── render/            # tex_cache (bounded GPU ImageId LRU pools)
```

*Sibling `*_tests.blood` files live directly next to each module for Blood's targeted `blood test` inner loop.*

---

## 4. Data Model & SQLite Schema (`pkg/bsqlite`)

WAL mode enabled, single local database in the OS standard data directory (`$XDG_DATA_HOME/shiro/library.db` on Linux, `~/Library/Application Support/shiro/library.db` on macOS, `%LOCALAPPDATA%/shiro/library.db` on Windows). Zero network calls.

```sql
CREATE TABLE folders (
    id          INTEGER PRIMARY KEY,
    path        TEXT NOT NULL UNIQUE,
    added_at    INTEGER NOT NULL,
    last_scan   INTEGER
);

CREATE TABLE series (
    id            INTEGER PRIMARY KEY,
    folder_id     INTEGER NOT NULL REFERENCES folders(id) ON DELETE CASCADE,
    path          TEXT NOT NULL UNIQUE,
    title         TEXT NOT NULL,
    sort_title    TEXT NOT NULL,
    author        TEXT,
    summary       TEXT,
    status        TEXT NOT NULL DEFAULT 'unread', -- unread|reading|completed|on_hold
    read_mode     TEXT,                           -- null=use default; rtl|ltr|webtoon
    cover_source  TEXT,                           -- archive/image path for cover extraction
    cover_entry   TEXT,                           -- optional entry name inside CBZ
    accent_top    TEXT,                           -- cached #RRGGBB dominant color 1 (pkg/kmeans)
    accent_bottom TEXT,                           -- cached #RRGGBB dominant color 2 (pkg/kmeans)
    chapter_count INTEGER NOT NULL DEFAULT 0,
    read_count    INTEGER NOT NULL DEFAULT 0,
    unread_count  INTEGER NOT NULL DEFAULT 0,
    last_read_at  INTEGER,
    added_at      INTEGER NOT NULL
);

CREATE TABLE chapters (
    id            INTEGER PRIMARY KEY,
    series_id     INTEGER NOT NULL REFERENCES series(id) ON DELETE CASCADE,
    path          TEXT NOT NULL UNIQUE,
    title         TEXT NOT NULL,
    chapter_num   REAL,
    volume_num    REAL,
    kind          TEXT NOT NULL,                  -- cbz|dir
    page_count    INTEGER NOT NULL DEFAULT 0,
    mtime         INTEGER NOT NULL,
    size_bytes    INTEGER NOT NULL,
    last_page     INTEGER NOT NULL DEFAULT 0,
    completed     INTEGER NOT NULL DEFAULT 0,
    new_flag      INTEGER NOT NULL DEFAULT 1,     -- persistent until opened
    last_read_at  INTEGER
);

CREATE TABLE collections (
    id    INTEGER PRIMARY KEY,
    name  TEXT NOT NULL UNIQUE
);

CREATE TABLE series_collections (
    series_id     INTEGER NOT NULL REFERENCES series(id) ON DELETE CASCADE,
    collection_id INTEGER NOT NULL REFERENCES collections(id) ON DELETE CASCADE,
    PRIMARY KEY (series_id, collection_id)
);

CREATE TABLE tags (
    series_id INTEGER NOT NULL REFERENCES series(id) ON DELETE CASCADE,
    tag       TEXT NOT NULL,
    PRIMARY KEY (series_id, tag)
);

CREATE TABLE settings (
    key   TEXT PRIMARY KEY,
    value TEXT NOT NULL
);
```

- **Performance at 1,000+ series / 10,000+ chapters:** Indices on `series(last_read_at DESC)`, `series(status)`, `series(sort_title)`, and `chapters(series_id, volume_num, chapter_num)`. Prepare statements once at DB open.
- **Startup auto-update:** Opens directly into cached SQLite library (zero UI blocking) and runs an incremental background diff scan comparing `(mtime, size_bytes)`. Manual rescan: `Ctrl+R` / `⌘R`.
- **Reader backdrop:** Automatically matches active `ThemePalette` polarity (`#0A0A0A` dark matte / `#FFF4F5` light matte — never adaptive cover tint inside Reader).
- **Strict format allowlist:** Scanner and decoder accept **only** `.png`, `.jpg`/`.jpeg`, `.webp`, `.avif`, and `.jxl`.
- **No in-app color picker:** Custom themes live strictly in `~/.config/shiro/themes/*.toml` and are selected via `ui.kit.select` (no custom canvas picker).
- **Settings persistence:** Stored under `settings` (`theme.preset`, `theme.custom_path`, `reader.default_mode`, `reader.direction`, `reader.cover_offset`, `library.auto_scan`, `keymap.overrides_json`, `motion.override`).

---

## 5. Theme Engine (`ThemePalette` + TOML + Adaptive Series Backdrop)

Zero hardcoded hex literals outside `src/theme/presets.blood` (all exact WCAG AA values live in [DESIGN.md](DESIGN.md)):

- **4 built-in presets:**
  1. **Blood** *(default)* — `#0D0D0D → #141012`, bone `#E6E4E0`, crimson CTA `#C01933 → #D92640` / `#FFFFFF`, glow `#DC1F3A → #FF4258`, parchment highlight `#D8C496`.
  2. **Gruvbox** *(warm)* — `#1D2021 → #282828`, cream `#EBDBB2`, `#FE8019 → #FABD2F` / `#1D2021`, highlight `#C7CA3B`.
  3. **Tokyo Night** *(blueish)* — `#16161E → #1A1B26`, `#C0CAF5`, `#7AA2F7 → #BB9AF7` / `#16161E`, cyan `#7DCFFF`.
  4. **Pink Bliss** *(light pastel)* — `#FFE8E6 → #FBEAF4`, plum `#341A29`, `#B81D64 → #CC2B74` / `#FFFFFF`, berry `#94114A`.
- **Drop-in custom themes (`~/.config/shiro/themes/*.toml`):** Parsed via `pkg/toml` per `DESIGN.md`'s exact schema (`frost_strength` clamped `[0.68, 0.96]`). Malformed files emit a non-blocking warning toast/banner naming the file and keep the active theme.
- **Adaptive Series Backdrop (Series Detail only, default ON):** `pkg/kmeans` (2 clusters) + `pkg/color` contrast clamping cached in SQLite `series.accent_top` / `accent_bottom`.

---

## 6. Zero-Stutter GPU Rendering & Prefetch Pipeline

```mermaid
sequenceDiagram
    participant UI as UI Thread (draw/loop)
    participant LRU as GPU TexCache (ImageId LRU)
    participant Q as Priority Decode Channel
    participant W as Worker Pool (PoolTasks)
    participant Disk as CBZ / Dir / Thumb Cache

    UI->>LRU: Request page N (or visible cover IDs)
    alt Cache Hit
        LRU-->>UI: ImageId (immediate zero-copy draw)
    else Cache Miss
        UI->>Q: Enqueue priority job (generation token)
        UI-->>UI: Render clean placeholder frame
        W->>Q: Pop highest-priority job
        W->>Disk: Read archive entry & decode RGBA8
        W-->>UI: Send DecodedFrame (gen, key, w, h, bytes)
        UI->>LRU: Drop stale gen / upload_image(mut sh)
        LRU->>LRU: Evict oldest unused via release_image
    end
```

- **Two separate GPU texture budgets:**
  - **Cover/Thumbnail Pool:** Downscaled (~320×480px) covers cached on disk (`store/thumbs.blood`); bounded GPU LRU (~160 covers, ~96 MB RGBA8 cap).
  - **Reader Page Pool:** Full-resolution pages strictly for active chapter; bounded GPU LRU (~256–384 MB RGBA8 cap).
- **Sliding prefetch window:** Viewing page `i` enqueues `i, i+1, i+2, i-1, i+3, i-2` (Webtoon: visible strip + 2 viewports ahead + 1 behind). Rapid flipping bumps a **generation counter** so stale jobs abort before decoding/uploading.
- **Virtualized Library Grid:** Emit `ui.View` nodes strictly for visible rows + 2 overscan rows.
- **Double-page spread pairing (`reader/spread.blood`):** Landscape pages (`w > h`) auto-solo; cover-offset (`o`) isolates page 1; odd trailing page renders solo (never duplicated); canonical **`640pt` seam** forces Single Page & hides Spread toggle on phones `< 640pt`, keeping Spread visible `>= 640pt` (defaults Single `< 900pt`, Spread `>= 900pt`).

---

## 7. Phased Implementation Roadmap

Each phase ends with passing `nix develop -c blood test` + runnable verification (`blood check && blood lint && blood build`).

| Phase | Deliverable | Exit Criteria |
|---|---|---|
| **0. Scaffold & Verify Deps** | `package.blood`, add official deps, create `src/theme/tokens.blood` from `DESIGN.md`, verify `pkg/image` support for PNG/JPEG/WebP/AVIF/JXL, verify `View.text_box` 2-line CJK clip & Linux frost/glass behavior. | Minimal `shiro` window opens on GPU with Blood backdrop gradient and `blood check && blood lint && blood build` clean. |
| **1. Theme Engine & Glass Kit** | `src/theme/*` (4 presets + `pkg/toml` loader + `pkg/kmeans` adaptive extractor) and `src/components/*` (unified glass rail, search capsule, pill bar, squircle cover card, continue card, progress bar). | Showcase renders all glass/pill/motion primitives (`<= 8` frosted overlays), loads a test `.toml` theme, and switches live. |
| **2. Local Storage & Scanner** | `src/logic/store/*` (`bsqlite` schema, prepared statements, WAL, thumb cache), `src/logic/library/*` (natural CJK/numeric sort, incremental scanner), `src/logic/media/*` (`zip`, `image`, `ComicInfo.xml`). | Unit tests pass against synthetic CBZ/ZIP archives, image folders, Unicode/CJK names, and `ComicInfo.xml` via `MemFs` / `TempDir`. |
| **3. Library Home, Detail & Switcher** | `src/shell/frame.blood` (3-tier adaptive), `library.blood` (virtualized grid + Continue strip + empty state), `detail.blood` (shared-element `MORPH` handoff + adaptive backdrop + flat hairline volumes), native OS pickers, `/` search & `Ctrl+K` command palette. | Smooth scrolling with synthetic 1,000+ series index; `h/j/k/l` navigation; real local folder populates covers async; zero UI blocking. |
| **4. GPU Reader (All 3 Modes)** | `src/logic/reader/*` (`spread.blood`, `prefetch.blood`, `viewport.blood`), `src/logic/render/tex_cache.blood`, `src/screens/reader.blood` (RTL/LTR single, double spread, webtoon, zoom/pan, split-truncation pill, RTL mirrored scrubber, auto-hiding HUD). | Zero-stutter page flipping on real CBZ volumes; progress persists automatically to SQLite on turn/exit; `640pt` seam verified. |
| **5. Settings View** | `src/screens/settings.blood` (persistent full-width `.glass-pill` tab bar: `Appearance · Reader · Library · Shortcuts` — no `All` tab — above one full-width `.glass-slab` panel; `Reload`, `Adaptive Backdrop` switch, `Motion` wired to `ui.Session.set_motion`, folder manager, single-source shortcuts, confirmation-gated destructive actions). | Built-in & `.toml` themes update all views live; malformed TOML shows non-blocking warning; settings persist across restart. |
| **6. Polish, Audit & Ship** | Hardening (corrupt CBZ banners, missing folder warnings, empty filter states, 80+ char isekai & unspaced CJK titles, modal focus traps), `ui.Window.headless` zero-alloc idle tests, `blood profile` hot-path check, cross-platform checks, and final `impeccable` review. | `blood check`, `blood lint`, `blood test`, `blood build`, `nix flake check` clean; visual check at `1440×900`, `768×1024`, `390×844`, `320×640`. |

---

## 8. Verification & Test Strategy

- **Pure domain tests (`blood test`):**
  - Natural & CJK title/chapter sorting (`ch2` < `ch10`, `第2話` < `第10話`, `Vol 01` vs extras).
  - Double-page spread pairing matrix (RTL/LTR, cover offset on/off, landscape auto-solo, odd trailing page, `640pt` seam).
  - `ComicInfo.xml` parser (valid, missing fields, malformed XML, CJK UTF-8).
  - Keymap dispatch & Vim chord state (`gg`, `G`, `h/l` inversion under RTL vs LTR).
  - Theme contrast math (`ThemePalette` luminance checks across all 4 presets + adaptive `pkg/kmeans` clamping + malformed TOML handling).
- **UI & performance tests (`ui.FakeShell` + `ui.Window.headless` + `ui.OutlineText`):**
  - Zero heap-allocation growth on idle/warm frames (`@budget(max_heap_allocs: 0)` / `std.perf.heap_allocs()`).
  - Virtualized grid window math verifying only visible rows mount at 1,500 synthetic series.
  - State persistence round-trips against `TempDir` SQLite DB.
- **Visual reference:** [shiro-preview.html](.impeccable/mocks/shiro-preview.html) and [DESIGN.md](DESIGN.md).
