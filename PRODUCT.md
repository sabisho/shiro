# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

## Stack

BloodLang (`flake.nix` pins Blood 0.0.24 dev shell) with Blood's official GPU-rendered UI framework (`pkg/ui`, `pkg/ui.app`, `pkg/ui.desktop`, `pkg/ui.tokens`). Cross-platform native desktop targeting Linux, macOS, and Windows from day one. Supporting official Blood packages include `pkg/bsqlite` (local index/progress/collections), `pkg/toml` (custom theme files), `pkg/kmeans` + `pkg/color` (adaptive cover-art dominant gradients), `pkg/image`, `pkg/zip`, `pkg/xml`, `pkg/walk`, `pkg/fuzzy`, `pkg/cache`, and `pkg/motion`.

## Users

Manga collectors and dedicated readers who maintain a curated local library of folders and CBZ/ZIP archives on desktop computers (laptops and external monitors). They read in extended sessions and expect fast, keyboard-driven navigation through both the library and individual chapters without distraction or lag. (Inferred from confirmed local-library, keyboard-first, and large-scale answers.)

## Product Purpose

Deliver a fast, offline-first, GPU-rendered native desktop manga reader built on Blood's official UI framework. Success means zero-stutter page flipping and scrolling across single-page (RTL/LTR), double-page spread, and vertical webtoon modes; effortless browsing and progress tracking across large local libraries (1,000+ series, 10,000+ chapters); and fluid keyboard-first control with distraction-free fullscreen reading.

## Positioning

A strictly local, offline-first, zero-network native manga reader built end-to-end in BloodLang on Blood's own GPU UI framework — combining immediate frame-budgeted reading performance, large-library responsiveness, and vim-style keyboard mastery with zero cloud accounts, remote catalogs, or network dependencies.

## Operating Context

- Desktop reading environments across Linux, macOS, and Windows, including HiDPI displays and multi-session local reading.
- Local filesystem libraries structured as folders of images and CBZ/ZIP archives, optionally accompanied by `ComicInfo.xml` metadata.
- Large personal collections scaling to 1,000+ series and 10,000+ chapters with international titles and filenames (including Japanese, Korean, and Chinese CJK text).

## Capabilities and Constraints

### Confirmed v1 capabilities
- **Local media ingestion:** Folders of images and CBZ/ZIP archives only. In v1, **PNG, JPEG, and WebP** decode natively; **AVIF and JPEG-XL (`.jxl`)** are detected and surfaced with non-blocking warnings until codec support lands in `pkg/image` (no GIF/BMP/TIFF, no PDF, no OPDS/self-hosted servers, no online sources/extensions in v1).
- **Offline-first & zero network:** Purely local files; automatic incremental diff scan on app startup (plus manual rescan `Ctrl+R`); covers extracted from archives/folders; optional read-only `ComicInfo.xml` metadata parsing.
- **GPU-rendered reading modes:** RTL/LTR single-page, double-page spreads, and vertical webtoon/long-strip scrolling with zero-stutter prefetching, zoom/pan, and distraction-free fullscreen.
- **Library management:** Series grouping, reading status, progress tracking, collections/tags, local search/filtering, and a primary view combining a Continue Reading strip with the full series cover grid.
- **Local persistence:** Embedded SQLite via `pkg/bsqlite` (single local database file for fast indexing, progress, and collections at 1,000+ series scale).
- **Keyboard-first workflow:** Vim-like/customizable shortcuts, quick switcher, and full keyboard navigation across library and reader.
- **Customizable themes (TOML) & adaptive series backdrop:** 4 built-in presets (**Blood** default inspired by `blood-lang.org`, **Gruvbox**, **Tokyo Night**, and **Pink Bliss** inspired by `pink-bliss-uwu`) plus drop-in custom `.toml` theme files under `~/.config/shiro/themes/` picked via dropdown in Settings; opening a grouped series adapts the backdrop with a contrast-safe dominant-color gradient extracted from its cover art (toggleable).
- **Adaptive responsive layout:** 3-tier fluid layout spanning wide desktops (`>= 1180px`), narrow/split-screen/vertical monitors & tablets (`640–1179px` with slide-over drawer), and phone/vertical screens (`< 640px` with thumb-zone bottom navigation bar and single-page Reader auto-switch).
- **Scale & fidelity:** Smooth scrolling and responsiveness at 1,000+ series and 10,000+ chapters; HiDPI/sharp scaling; CJK & Unicode filename/title support (`Noto Sans JP`, `KR`, `SC`).
- **Accessibility & clean UI:** WCAG AA `>= 4.5:1` contrast across every built-in theme, semantic focusable controls, `>= 44×44pt` touch targets on narrow/mobile screens, reduced-motion compliance, and zero developer jargon in user-facing UI copy.

### Constraints
- Written in BloodLang using Blood's official UI library/framework (`pkg/ui` / `pkg/ui.app`) to render on the GPU.
- Cross-platform desktop from day one (Linux, macOS, Windows).
- Strictly offline — zero network requests, no online catalogs, no telemetry.
- No invented brand claims, benchmarks, or fabricated library metrics.

### Open / undecided decisions
- **Official app name:** `shiro` (repository folder: `bloody-read`).
- **Image codec verification:** Verify native support for AVIF and JPEG-XL (`.jxl`) in Blood's official `pkg/image` during Phase 0 before writing decoder code.
- **Multi-window reading:** Not selected for v1 (single main window unless changed later).
- **Rich reader tools:** Page color/contrast filters, bookmarks/notes, and export/backup were not selected for v1.

## Brand Commitments

- Official display name: **`shiro`**.
- Repository directory: `bloody-read`.
- No pre-existing logo, wordmark, or visual identity assets.

## Evidence on Hand

- Empty greenfield repository containing only `flake.nix` (Blood 0.0.24 dev shell), `flake.lock`, and `.agents/skills/blood`.
- No sample manga archives, screenshots, mockups, or existing UI code are present yet.

## Product Principles

1. **Artwork leads, chrome vanishes:** During reading, the manga page is the entire surface; controls stay accessible by keyboard or subtle reveal without competing with the art.
2. **Instantaneous at scale:** Flipping pages, panning, and scrolling a 1,000+ series library must feel immediate and stutter-free via GPU rendering and prefetching.
3. **Offline sovereignty:** Everything lives on the user's disk — files, covers, metadata, progress, and settings — with zero network dependency.
4. **Keyboard mastery without guesswork:** Every action is reachable cleanly via predictable (and customizable) keyboard shortcuts alongside mouse/trackpad interaction.
5. **Respect international collections:** CJK and Unicode titles, filenames, RTL reading order, and spread pairing are first-class, never afterthoughts.

## Accessibility & Inclusion

- Full keyboard-only navigation across the library, quick switcher, settings, and reader.
- Native Blood motion tokens (`ui.motion.*`) running smoothly at `ui.MotionPref.Full` with zero `enter_dy` text jitter (no separate Motion picker in v1 Settings; see `DESIGN.md`).
- HiDPI / sharp text and image scaling across desktop displays.
- First-class Unicode and CJK script handling for Japanese, Korean, and Chinese titles and filenames.
