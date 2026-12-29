# shiro — Playbook B Migration Plan

> **Branch:** `refactor/app-architecture` (branched from `main` at `5d22751`).
> **Status:** **Complete** — Phases 1–5 implemented, verified, and committed.

---

## 1. Phase 1 Baseline Results

*(Note: `docs/APP_ARCHITECTURE.md` was already staged by the user when Phase 1 began; it is preserved and carried onto `refactor/app-architecture`.)*

| Gate | Command | Result |
| :--- | :--- | :--- |
| Style / consistency gate | `./scripts/check_consistency.sh` | **PASS** — `ok: all architecture, module-boundary, and style consistency checks passed` |
| Type / borrow check | `nix develop -c blood check` | **PASS** — `ok: check` |
| `shiro` unit tests | `nix develop -c blood test 'shiro.*' --all-reaching` | **PASS** — `137 / 137 passed, 0 failed` |
| Full workspace tests | `nix develop -c blood test` | **Partial (upstream)** — `2228 passed, 121 failed` (all 121 failures are inside vendored `pkg/ui` host/ABI tests; **0 failures in `shiro.*`**) |
| Workspace lint | `nix develop -c blood lint` | **Pre-existing warnings (exit 1)** — includes `pkg/*` advice plus `203` lines under `src/`: `71 silent_catch`, `70 empty_catch_swallow`, `31 unwired_export`, `10 needless_clone`, `9 bool_param_flag`, `3 unused_local`, `3 swappable_str_params`, `3 silent_try_discard`, `2 manual_for_else`, `1 unmarked_copy` |
| Build | `nix develop -c blood build` | **PASS** — `ok: built shiro.main -> shiro` |

---

## 2. 5-Module Mapping & Omitted Modules

`shiro` is a single-package Blood project (`package.blood`), so per `APP_ARCHITECTURE.md` §0.2 the 5 modules map to strict top-level directories under `src/` (enforced by static lints/import checks in Phase 5 rather than inventing empty workspace packages).

### Explicitly Omitted Optional Capabilities / Modules
- **Networking / HTTP / TLS / Remote Catalogs / OPDS** — `shiro` is 100% offline-first with zero telemetry.
- **IPC / Daemon / Multi-process Bridge** — single-process native desktop app using in-process `std.tasks` channels.
- **Auth / Keychain / Accounts / Cloud Sync** — no user accounts or credentials.
- **In-App File Browser & In-App Color Picker** — uses native OS pickers (`UT-1`) and `~/.config/shiro/themes/*.toml`.

### Current File → Target Module Mapping

| Target Module | Existing Files | Key Boundary Leaks to Fix |
| :--- | :--- | :--- |
| **`app-core`** *(pure domain, zero UI, zero OS/FS)* | `src/logic/library/sort.blood`<br/>`src/logic/media/comic_info.blood`<br/>`src/logic/reader/spread.blood`<br/>`src/logic/reader/prefetch.blood`<br/>`src/logic/reader/viewport.blood` *(minus `ui.kit.SliderSpec`)*<br/>`src/logic/app/state.blood`<br/>`src/logic/input/keymap.blood` *(split pure table/FSM from `View.key`)*<br/>Pure parsers from `src/theme/toml_loader.blood` (`parse_custom_theme`, `color_from_hex`, `hex_of_color`) & `src/shell/command_palette.blood` (`rank_switcher_*`) | `viewport.blood` imports `ui.kit.SliderSpec`/`slider_ratio`/`slider_from_ratio`.<br/>`keymap.blood` mixes pure action resolution with `ui.KeyIn` / `ui.View.key`.<br/>`command_palette.blood` runs `pkg/fuzzy` inside `src/shell/`. |
| **`app-host`** *(FS, SQLite, archives, media decode, OS pickers)* | `src/logic/store/db.blood`, `queries.blood`, `thumbs.blood`<br/>`src/logic/media/source.blood`, `decoder.blood`<br/>`src/logic/library/scanner.blood`<br/>`src/platform/linux_portal.blood`<br/>`discover_custom_themes` from `src/theme/toml_loader.blood` | `toml_loader.blood` mixes `std.sys.Fs` I/O into `src/theme/`.<br/>`sync_db.blood` and `worker_io.blood` mix `ui.Window` / `ui.ImageId` calls directly into DB/worker orchestration. |
| **`app-link`** *(async orchestration, state bridge, GPU cache coordination)* | `src/logic/app/app_state.blood`, `msg.blood`, `workers.blood`, `worker_io.blood`, `sync_db.blood`, `handlers.blood`<br/>`src/logic/render/tex_cache.blood` *(or UI-side GPU pool adapter)* | `app_state.blood` holds `ui.kit.AccordionState` and `ui.kit.ToastQueue` directly.<br/>`workers.blood` references `ui.Color` and `ThemePalette`.<br/>`view_router.blood` and `loop.blood` live inside `src/logic/app/` instead of `app`! |
| **`app-ui`** *(tokens, themes, Layer 3 widgets, Layer 4 shells, icons, gallery)* | `src/theme/tokens.blood`, `presets.blood`, `styles.blood`, `adaptive.blood`<br/>Layer 3: `badge`, `banner`, `button`, `empty_state`, `hairline_row`, `icon_button`, `icons`, `keycap`, `popover_anchor`, `progress_bar`, `scrim`, `search_input`, `select`, `switch`, `toast`<br/>Layer 4: `modal`, `pill_bar`, generic frame extracted from `src/shell/frame.blood`<br/>*(New in Phase 3)*: standalone `gallery` entrypoint | `scrim.blood:15` has a literal `ui.Color.srgb(0,0,0,alpha)`.<br/>10 files in `src/components/` build inline `ui.Style`/`ui.Gradient`.<br/>`icons.blood` imports `NavDest` & `SettingsTab` (upward dependency).<br/>Missing unified spacing scale (`SPACE_*`) and Tier 3 `button.*`/`row.*` tokens. |
| **`app`** *(Layer 5 domain components, Layer 6 thin screens, app entrypoint)* | `src/main.blood`<br/>Entrypoint/router: `src/logic/app/loop.blood`, `view_router.blood`<br/>Layer 5: `brand_mark`, `cover_frame`, `cover_card`, `continue_card`, `confirm_modal`, `help_modal`, `shell/command_palette.blood`, nav icon dispatchers<br/>Layer 6: `src/screens/{library,continue,collections,detail,reader,settings}.blood` | Screens/shell still carry raw numeric spacing/padding/gap/height literals (`3, 5, 6, 10, 14, 18, 20, 34, 36, 38, 40, 42, 52pt`).<br/>`frame.blood` mixes shell geometry with domain `NavDest` labels/counts.<br/>`settings.blood` is 1,114 lines; `handlers.blood` is 1,128 lines. |

---

## 3. Phases 2–5 Plan (One Phase per Turn, Hard Pause Gate)

### Phase 2: Separate `app-core`, `app-host`, and `app-link`
1. Decouple pure domain code (`viewport.blood` slider math without `ui.kit`, pure `keymap` table/state without `ui.View`, pure `rank_switcher_*` fuzzy helper, pure TOML parser without `std.sys.Fs`) into `app-core`.
2. Move `discover_custom_themes` (`std.sys.Fs`) and keep DB/scanner/media/portal services cleanly inside `app-host`.
3. Move `view_router.blood` and `loop.blood` out of `src/logic/app/` into `app` entrypoint scope, and keep `workers.blood` free of `ThemePalette` UI types.
4. Keep all screens compiling and working, verify `blood check && blood test 'shiro.*' --all-reaching && blood build`.
5. Commit (`refactor(core): phase 2 separate domain core and host services`) and pause for approval.

### Phase 3: Build `app-ui` (Tokens, Native-Backed Widgets, Shells & Gallery)
1. Establish clear `app-ui` directory/module layout (`tokens/`, `theme/`, `widgets/`, `shells/`, `icons/`, `gallery/`).
2. Add collapsed Tier 1 spacing scale (`SPACE_0..SPACE_64`), concentric `inner_radius(outer, inset)`, Tier 2 semantic `bg.scrim` & `space.*` roles, and Tier 3 component tokens (`button.compact`, `button.regular`, `button.chrome`, `row.compact`, `row.regular`, `dialog.max_width`).
3. Move all component-private inline `ui.Style` / `ui.Gradient` / `ui.Color` calls out of widgets into `app-ui` styles, remove `NavDest`/`SettingsTab` from `icons.blood`, and convert button/icon-button widgets to closed semantic enum APIs (`ButtonVariant`, `ButtonSize`).
4. Build Layer 4 slot-owned shells (`AppShell`, `PageShell`, `DialogShell`, `BottomSheetShell`, `SlidingPillBar`) and a standalone `gallery` entrypoint showcasing every widget, state, shell, and all 4 built-in themes.
5. Verify `gallery`, `shiro` tests, and build pass. Commit (`refactor(ui): phase 3 ui library, layout shells, and gallery`) and pause for approval.

### Phase 4: Migrate Screens One by One
1. Migrate `continue`, `collections`, `library`, `detail`, `settings`, and `reader` sequentially into Layer 4 Layout Shells + Layer 5 domain components.
2. Replace all raw numeric padding/gap/button-height/row-height literals in screens with Tier 2 `space.*` roles and Tier 3 widget APIs.
3. Reconcile `AGENTS.md` rail width note (`224pt` vs `256pt`).
4. Verify full app build and `shiro` tests pass. Commit (`refactor(app): phase 4 migrate screens to layout shells`) and pause for approval.

### Phase 5: Lock Consistency with Automated Gates
1. Upgrade `./scripts/check_consistency.sh` (replacing standalone `check_screen_styles.sh`) to enforce:
   - zero `ui.*` imports in `app-core` and `app-host`,
   - zero raw colors (`#hex`, `0x...`, `Color.srgb`, `rgb(`, `rgba(`), inline `ui.Style`/`ui.Font`/`ui.Gradient`/`ui.GlassRim`, or magic layout numbers in Layer 6 screens.
2. Keep/expand WCAG AA contrast unit tests across all 4 built-in themes (including **Pink Bliss** light mode) and multi-breakpoint layout tests (`Desktop >= 1180`, `Tablet 640–1179`, `Phone < 640`).
3. Verify all gates pass, commit (`chore(ci): phase 5 automated consistency gates`), and present final summary.
