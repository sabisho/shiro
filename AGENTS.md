# shiro — Agent & Contributor Rules

Read [PRODUCT.md](PRODUCT.md), [DESIGN.md](DESIGN.md), and [ARCHITECTURE.md](ARCHITECTURE.md) before designing or implementing any feature in this repository. Every new screen, dialog, control, theme change, and animation **must** match the existing design system automatically without needing per-task reminders.

## Toolchain
- Pin: `flake.nix` pins **Blood `0.0.25`**. Always run Blood via `nix develop -c blood` (bare `blood` on `PATH` may be older).
- Inner loop: `nix develop -c blood test`. Finish gate: `nix develop -c blood check && nix develop -c blood lint && nix develop -c blood build`.
- Commit `PRODUCT.md`, `DESIGN.md`, `ARCHITECTURE.md`, `AGENTS.md`, `UPSTREAM_TODOS.md`, `.impeccable/config.json`, `.impeccable/design.json`, `.impeccable/surfaces/`, and `package.lock`.

## Golden Rules (Non-Negotiable)
1. **Official Blood APIs only — zero custom UI math or reimplementations.**
   - Use Blood's official `pkg/ui`, `ui.kit`, `ui.motion`, `pkg/motion`, `pkg/toml`, `pkg/bsqlite`, `pkg/kmeans`, and `pkg/color`.
   - Use `ui.Box { align, justify }`, `ui.TextAlign.Center`, `v.grid(...)`, and `ui.kit.*` widgets — never write custom positioning math, custom decoders, custom color pickers, or custom animation easing/spring formulas.
2. **One unified smoked-glass material (`DESIGN.md` → Colors → Unified Glass Token Matrix).**
   - Every floating glass surface (sidebar rail, search capsule, circle buttons, Settings pill bar, active Settings card, mobile bottom dock, drawer, Reader HUD, modals, toasts) uses the **exact same** `frost: 0.84`, `ui.Glass.Surface`/`.Pill`, `ui.GlassRim`, tint fill, and rim.
   - **Overlay rules:** always pass **`blocks_input: false`** on non-modal `overlay: true` surfaces (defaults to `true`!). Keep **simultaneous frosted overlays `<= 8`** (`MAX_FROSTED = 8` in `mac/metal_mac.m`). Ensure AA contrast even without backdrop blur (Windows/Linux render tinted rim-lit glass). `ui.Gradient` is strictly horizontal/vertical (`vertical: bool`), not diagonal.
   - **Floating-only glass:** never nest glass inside glass. `Collections & Folders` lists and `Series Detail` volume rows stay flat `1pt` hairline rules.
3. **Tokenized theming — zero hardcoded hex literals in views.**
   - Once Phase 0 creates `src/theme/theme.blood`, **every** color, rim, scrim, focus ring, switch track, danger state, radius, spacing, and motion token must come from `ThemePalette` / design tokens. Note `ui.tokens.Theme` is strictly `.Dark | .Light` — pair `ui.kit` headless FSMs (`AccordionState`, `PopoverState`, `ToastQueue`, `SwitchPose`, `SwitchTrack`, `Odometer`) with `ThemePalette`-styled `ui.View` primitives (or `ThemeScopeStack`) for custom presets.
   - Built-in presets: **Blood** *(default)*, **Gruvbox**, **Tokyo Night**, **Pink Bliss** *(light)*. Custom themes live strictly in `~/.config/shiro/themes/*.toml` (picked via `ui.kit.select`). Never build an in-app color picker.
4. **3-tier adaptive layout with one canonical `640pt` Phone/Tablet seam.**
   - **`>= 1180pt` (Desktop):** collapsible inset floating glass rail (`256pt` / `[` shortcut), full-width search bar.
   - **`640–1179pt` (Tablet / Split):** inset slide-over glass drawer; Reader Spread toggle remains **visible** (defaults Single `< 900pt`, Spread `>= 900pt`).
   - **`< 640pt` (Phone / Narrow):** floating bottom dock (`Library · Continue · Browse · Settings`); Reader **forces Single Page and hides the Spread toggle**; touch targets `>= 44×44pt`.
   - Settings uses a **persistent full-width `.glass-pill` tab bar** (`Appearance · Reader · Library · Shortcuts` — no `All` tab) above one full-width active section card; future tabs share width equally.
5. **Native Blood motion only (`ui.motion.*` presets).**
   - Use only Blood's named tokens (`INSTANT`, `LEAD`, `TRAIL`, `SWIFT`, `SNAP`, `POP`, `GLIDE`, `MORPH`, `SETTLE`, `REFLOW`) — no custom `Spring { duration, bounce }` numbers.
   - Animations run with `scene.prefer(.Full)` (no Motion picker in Settings; see `DESIGN.md`). Never combine `View.spring` with `Style.animate` / `Style.transition` on the same node. Never apply `enter_dy` or container `fade_enter` to text-bearing views, cards, modals, or menus (prevents sub-pixel vertical jitter and alpha-fade glyph blur). Never animate `frost` blur strength or idle 1,000+ cover tiles.
6. **Strict product scope & copy hygiene.**
   - **Offline-first, zero network, zero telemetry.**
   - **Media scope:** CBZ/ZIP archives and image folders only. In v1, **PNG, JPEG, and WebP** decode natively; **AVIF and JPEG-XL (`.jxl`)** are recognized and reported as unsupported until `pkg/image` adds codecs. Do not add unsupported formats or custom decoders.
   - **Zero jargon:** never put package names (`pkg/*`), `SQLite`, raw paths, or spec notes in primary UI copy.
   - **Long-title & CJK rules:** 2-line clamp on grid/continue/volume titles (`overflow-wrap: anywhere`), unabridged fluid hero title on Series Detail, and **split truncation** on the Reader title pill (`series_name` ellipses first; `· Vol. X` never truncates).
   - **RTL Reader:** when reading RTL, mirror scrubber and chevrons (`dir="rtl"`, `‹` = Next, `›` = Prev).
   - **Destructive actions:** always gate irreversible actions (Reset Progress, Remove folder, Mark All Read) behind a confirmation `ui.kit.dialog`.
   - **Dynamic single-source counts & shortcuts:** never duplicate static counts or shortcut lists across views.
7. **Optimal from day one — write the fastest, cleanest code on the first pass.**
   - **Zero-alloc warm paths:** mark frame/hot-path helpers `@budget(max_heap_allocs: 0)` where feasible; reuse buffers with `.clear()`, pre-size with `Vec.with_capacity`, and scope scratch work inside `provide { std.mem.Arena }`.
   - **Ownership discipline:** borrow (`view`) by default; use `move` / `std.mem.take` instead of `.clone()` in hot loops or render passes.
   - **Never block the UI thread:** run filesystem walks, archive decompression, image decoding, SQLite writes, and `pkg/kmeans` extraction on worker tasks (`std.tasks.PoolTasks` + bounded `Channel` + `Waker`).
   - **Scale-first structures:** virtualize 1,000+ series / 10,000+ chapters (emit only visible rows + 2 overscan rows); prepare SQLite statements once with indices and incremental `(mtime, size_bytes)` diff scans; use O(1) lookups where accessed per frame/item.
   - **GPU & texture discipline:** decode covers to target thumbnail size (~320×480px), keep separate bounded LRU `ImageId` pools (covers vs active chapter pages), abort stale prefetch jobs with a generation counter, explicitly call `release_image` on eviction, and never re-upload unchanged textures.
   - **Verify instead of guessing:** back hot-path claims with `nix develop -c blood bench` / `blood profile` rather than leaving optimization debt for later refactors.

## Before Finishing Any UI Change
1. Check every new feature against the **Adding a New Feature Checklist** in [DESIGN.md](DESIGN.md).
2. If updating the design preview (`.impeccable/mocks/shiro-preview.html`), run:
   - `impeccable detect --json '.impeccable/mocks/shiro-preview.html'` (0 errors, 0 warnings)
   - Visually inspect desktop (`1440×900`), tablet (`768×1024`), and mobile (`390×844`) captures.
3. Verify keyboard navigation, `:focus-visible`, `>= 44×44pt` touch targets, crisp text arrival (zero `enter_dy` / container fade blur), and WCAG AA (`>= 4.5:1`) contrast across all 4 built-in themes (including **Pink Bliss** light mode).
