# shiro — Agent & Contributor Rules

Read [PRODUCT.md](PRODUCT.md), [DESIGN.md](DESIGN.md), and [ARCHITECTURE.md](ARCHITECTURE.md) before designing or implementing any feature in this repository. Every new screen, dialog, control, theme change, and animation **must** match the existing design system automatically without needing per-task reminders.

## Toolchain
- Pin: `flake.nix` pins **Blood `0.0.30`**. Always run Blood via `nix develop -c blood` (bare `blood` on `PATH` may be older).
- Inner loop: `nix develop -c blood test`. Finish gate: `./scripts/check_consistency.sh && nix develop -c blood check && nix develop -c blood lint && nix develop -c blood build`.
- **Component reuse:** reuse `src/ui/*` and `src/app/components/*` (one file per component; text buttons in `src/ui/widgets/button.blood`, icon buttons in `src/ui/widgets/icon_button.blood`, blocking scrims in `src/ui/widgets/scrim.blood`, popover clamping in `src/ui/widgets/popover_anchor.blood`). Never add inline `ui.Style`, `ui.Font`, `ui.Color`, `ui.Gradient`, `ui.GlassRim`, or hex literals in `src/screens/` or `src/shell/` — run `./scripts/check_consistency.sh` to enforce. Keep single-use styles inside their owning component.
- Commit `PRODUCT.md`, `DESIGN.md`, `ARCHITECTURE.md`, `AGENTS.md`, `UPSTREAM_TODOS.md`, `.impeccable/config.json`, `.impeccable/design.json`, `.impeccable/surfaces/`, and `package.lock`.

## Golden Rules (Non-Negotiable)
1. **Official Blood APIs only — never patch vendored packages or add workarounds.**
   - Use Blood's official `pkg/ui`, `ui.kit` (headless FSMs & geometry paired with `ThemePalette` components), `ui.motion`, `pkg/motion`, `pkg/toml`, `pkg/bsqlite`, `pkg/kmeans`, `pkg/color`, `pkg/cache`, and `pkg/walk` wherever they provide what we need. Confirm APIs in the pinned `pkg/` source before using them — never guess.
   - **Never patch `pkg/ui`, any vendored package, or rendered output.** Do not build hand-made replacements, patched internals, or bolted-on hacks.
   - **If the framework lacks something:** record it in [UPSTREAM_TODOS.md](UPSTREAM_TODOS.md) with the upstream issue number, stop and report options (official OS API, established library, or dropping the feature), and wait for approval. Do not add new workarounds.
   - **Current approved exceptions:** `src/host/platform/linux_portal.blood` (temporary Linux picker until `anomalyco/blood#171` ships), `src/ui/icons/icons.blood` (vector icons since Linux `v.system_symbol` falls back to Unicode glyphs), and themed `src/ui/widgets/*` wrappers built with `ThemePalette` + `View` primitives / `ui.kit` headless FSMs (since `ui.tokens.Theme` is strictly `.Dark | .Light` — stays as an exception until `pkg/ui` accepts custom themes, see `UT-6`). OS drag-and-drop waits for upstream `anomalyco/blood#166`. Scrollbars wait for upstream `anomalyco/blood#485` (`UT-10`).
   - Use `ui.Box { align, justify }`, `ui.TextAlign.Center`, `v.grid(...)`, and `ui.kit.*` widgets/FSMs — never write custom positioning math, custom decoders, custom color pickers, or custom animation easing/spring formulas.
2. **Modular single-source structure — keep logic separate from UI.**
   - Organize `src/` into `core/` (pure domain, zero `ui.*`, zero `std.sys.*`), `host/` (FS, SQLite, archives, media decode, OS pickers, zero `ui.*`), `link/` (async orchestration, state bridge, GPU texture pool), `ui/` (`tokens/`, `theme/`, `widgets/`, `shells/`, `icons/`, `gallery/` — zero domain knowledge), `app/` (Layer 5 domain components, router, event loop), `shell/` (adaptive frame & command palette), and `screens/` (Layer 6 thin screen content — **must not set their own style values**).
   - Share UI and logic that serve the same purpose using a few clear options for differences. Do not force unrelated things into one component or add unused abstractions. Remove dead, duplicated, and superseded code promptly.
3. **One unified smoked-glass material (`DESIGN.md` → Colors → Unified Glass Token Matrix).**
   - Every floating glass surface (sidebar rail, search capsule, circle buttons, Settings pill bar, active Settings card, mobile bottom dock, drawer, Reader HUD, modals, toasts) uses the **exact same** `frost: 0.84`, `ui.Glass.Surface`/`.Pill`, `ui.GlassRim`, tint fill, and rim.
   - **Overlay rules:** always pass **`blocks_input: false`** on non-modal `overlay: true` surfaces (defaults to `true`!). Keep **simultaneous frosted overlays `<= 8`** (`MAX_FROSTED = 8` in `mac/metal_mac.m`). Ensure AA contrast even without backdrop blur (Windows/Linux render tinted rim-lit glass). `ui.Gradient` is strictly horizontal/vertical (`vertical: bool`), not diagonal.
   - **Floating-only glass:** never nest glass inside glass. `Collections & Folders` lists and `Series Detail` volume rows stay flat `1pt` hairline rules.
4. **Tokenized theming — zero hardcoded hex literals in views.**
   - Every color, rim, scrim, focus ring, switch track, danger state, radius, spacing, and motion token must come from `ThemePalette` / `src/ui/tokens/` & `src/ui/theme/` tokens. Note `ui.tokens.Theme` is strictly `.Dark | .Light` — pair `ui.kit` headless FSMs (`AccordionState`, `PopoverState`, `MenuState`, `ToastQueue`, `REGULAR_SWITCH`/`SwitchPose`/`SwitchTrack`, `slider_*`) with `ThemePalette`-styled components.
   - Built-in presets: **Blood** *(default)*, **Gruvbox**, **Tokyo Night**, **Pink Bliss** *(light)*. Custom themes live strictly in `~/.config/shiro/themes/*.toml`. Never build an in-app color picker.
5. **3-tier adaptive layout with one canonical `640pt` Phone/Tablet seam.**
   - **`>= 1180pt` (Desktop):** collapsible inset floating glass rail (`224pt` / `[` shortcut), full-width search bar.
   - **`640–1179pt` (Tablet / Split):** inset slide-over glass drawer; Reader Spread toggle remains **visible** (defaults Single `< 900pt`, Spread `>= 900pt`).
   - **`< 640pt` (Phone / Narrow):** floating bottom dock (`Library · Continue · Browse · Settings`); Reader **forces Single Page and hides the Spread toggle**; touch targets `>= 44×44pt`.
   - Settings uses a **persistent full-width `.glass-pill` tab bar** (`Appearance · Reader · Library · Shortcuts` — no `All` tab) above one full-width active section card; future tabs share width equally.
6. **Native Blood motion only (`ui.motion.*` presets).**
   - Use only Blood's named tokens (`INSTANT`, `LEAD`, `TRAIL`, `SWIFT`, `SNAP`, `POP`, `GLIDE`, `MORPH`, `SETTLE`, `REFLOW`) — no custom `Spring { duration, bounce }` numbers.
   - Animations run with `scene.prefer(.Full)` (no Motion picker in Settings; see `DESIGN.md`). Never combine `View.spring` with `Style.animate` / `Style.transition` on the same node. Never apply `enter_dy` or container `fade_enter` to text-bearing views, cards, modals, or menus (prevents sub-pixel vertical jitter and alpha-fade glyph blur). Never animate `frost` blur strength or idle 1,000+ cover tiles.
7. **Strict product scope & copy hygiene.**
   - **Offline-first, zero network, zero telemetry.**
   - **Media scope:** CBZ/ZIP archives and image folders only. In v1, **PNG, JPEG, and WebP** decode natively; **AVIF and JPEG-XL (`.jxl`)** are recognized and reported as unsupported until `pkg/image` adds codecs. Do not add unsupported formats or custom decoders.
   - **Native pickers & command palette:** Use system native file/folder pickers on every platform (no in-app file browser). Keep the `Ctrl+K` / `⌘K` Command Palette.
   - **Zero jargon:** never put package names (`pkg/*`), `SQLite`, raw paths, or spec notes in primary UI copy.
   - **Long-title & CJK rules:** 2-line clamp on grid/continue/volume titles (`overflow-wrap: anywhere`), unabridged fluid hero title on Series Detail, and **split truncation** on the Reader title pill (`series_name` ellipses first; `· Vol. X` never truncates).
   - **RTL Reader:** when reading RTL, mirror scrubber and chevrons (`dir="rtl"`, `‹` = Next, `›` = Prev).
   - **Destructive actions:** always gate irreversible actions (Reset Progress, Remove folder, Mark All Read) behind a confirmation dialog.
   - **Dynamic single-source counts & shortcuts:** never duplicate static counts or shortcut lists across views.
8. **Optimal from day one — write the fastest, cleanest code on the first pass.**
   - **Zero-alloc warm paths:** mark frame/hot-path helpers `@budget(max_heap_allocs: 0)` where feasible; reuse buffers with `.clear()`, pre-size with `Vec.with_capacity`, and scope scratch work inside `provide { std.mem.Arena }`.
   - **Ownership discipline:** borrow (`view`) by default; use `move` / `std.mem.take` instead of `.clone()` in hot loops or render passes.
   - **Never block the UI thread:** run filesystem walks, archive decompression, image decoding, SQLite writes, and `pkg/kmeans` extraction on worker tasks (`std.tasks.PoolTasks` + bounded `Channel` + `Waker`).
   - **Scale-first structures:** virtualize 1,000+ series / 10,000+ chapters (emit only visible rows + 2 overscan rows); prepare SQLite statements once with indices and incremental `(mtime, size_bytes)` diff scans; use O(1) lookups where accessed per frame/item.
   - **GPU & texture discipline:** decode covers to target thumbnail size (~320×480px), keep separate bounded LRU `ImageId` pools (covers vs active chapter pages), abort stale prefetch jobs with a generation counter, explicitly call `release_image` on eviction, and never re-upload unchanged textures.
   - **Verify instead of guessing:** back hot-path claims with `nix develop -c blood bench` / `blood profile` rather than leaving optimization debt for later refactors.

## Whole-App Architecture Rules (`docs/APP_ARCHITECTURE.md`)
Read [docs/APP_ARCHITECTURE.md](docs/APP_ARCHITECTURE.md), [docs/COMPONENT_CATALOG.md](docs/COMPONENT_CATALOG.md), and [docs/MIGRATION_PLAN.md](docs/MIGRATION_PLAN.md) alongside the root docs above. These rules merge with (and never override) the Golden Rules:

1. **Omit Unused Modules:** Only create modules `shiro` actually uses (no networking, no IPC daemon, no auth/keychain, no empty stub folders, no unrequested features).
2. **Branch, Pause & Commit:** Refactor on a dedicated branch (`chore/*` or `refactor/*`). Execute one phase at a time, commit after each passing phase, and wait for user approval before starting the next phase.
3. **Respect the 5-Module Boundaries:** Put pure business logic in `app-core`, OS/FS/DB/archive/media/picker I/O in `app-host`, async orchestration/state snapshots in `app-link`, reusable UI/tokens/widgets/shells/icons in `app-ui`, and thin screen assembly + domain components in `app`.
4. **Native Behavior, Custom Skin:** Always wire widgets, text inputs, navigation, focus, and accessibility through Blood's official `pkg/ui` and `ui.kit` APIs/headless FSMs. Apply `shiro`'s visual identity strictly via `app-ui` tokens — never reimplement native interaction mechanics from scratch (approved `UPSTREAM_TODOS.md` exceptions remain tracked there).
5. **Never patch visual issues locally in a screen/page file.** Edit the corresponding token, widget, or shell in `app-ui` so the change propagates everywhere.
6. **Never add raw style escape hatches to shared widgets.** Use semantic enums (`ButtonSize`, `ButtonVariant`, `SpaceRole`). If a needed variant does not exist, add it to `app-ui`, register it in `docs/COMPONENT_CATALOG.md`, and showcase it in `gallery` first.
7. **Every new screen must use an approved Layout Shell.** Do not hand-roll sidebars, page headers, outer padding, or modal frames.
8. **Zero raw styling in Layer 6 (`screens/`).** No raw hex/RGBA colors, no magic pixel numbers, no inline SVGs, and no direct framework styling calls.
9. **Run all consistency gates before finishing any task:** core unit tests, static consistency gate (`./scripts/check_consistency.sh`), token/contrast tests, and multi-breakpoint visual/layout verification (`Compact`, `Medium`, `Expanded`).

## Before Finishing Any UI Change
1. Check every new feature against the **Adding a New Feature Checklist** in [DESIGN.md](DESIGN.md).
2. If updating the design preview (`.impeccable/mocks/shiro-preview.html`), run:
   - `impeccable detect --json '.impeccable/mocks/shiro-preview.html'` (0 errors, 0 warnings)
   - Visually inspect desktop (`1440×900`), tablet (`768×1024`), and mobile (`390×844`) captures.
3. Verify keyboard navigation, `:focus-visible`, `>= 44×44pt` touch targets, crisp text arrival (zero `enter_dy` / container fade blur), and WCAG AA (`>= 4.5:1`) contrast across all 4 built-in themes (including **Pink Bliss** light mode).
