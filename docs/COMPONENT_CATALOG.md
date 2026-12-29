# shiro — Component Catalog & Native API Map

> **Phase 1 Audit Inventory** (Playbook B, `refactor/app-architecture`). Zero source-code edits have been made yet. This catalog documents every current UI token, widget, shell, domain component, and native Blood `pkg/ui` / `ui.kit` mapping as the baseline for Phases 3–5.

---

## 1. Native-First Escalation Summary

Because `ui.tokens.Theme` is strictly binary (`.Dark | .Light`, see `UPSTREAM_TODOS.md` UT-6), `shiro` follows Step 2 of the Native-First Escalation Ladder inside `app-ui`: wire interaction/behavior/accessibility through official `pkg/ui` primitives and `ui.kit` headless FSMs/geometry, and apply `ThemePalette`-driven smoked-glass skins centrally.

| Control / Surface | Current File | Official Blood / `ui.kit` API | Accessibility & Behavior | Exception / Gap |
| :--- | :--- | :--- | :--- | :--- |
| Primary CTA Button | `src/components/button.blood` (`primary_cta`) | `View.button_styled` | Native button focus, click, keyboard activation | Needs closed `ButtonVariant` / `ButtonSize` enum API |
| Capsule Action Button | `src/components/button.blood` (`action_button`) | `View.button_box` (enabled); `View.open_row` + `ui.DISABLED` (busy/disabled) | `ui.DISABLED` when busy | `UT-8` (no native `disabled` param on `button_box`) |
| Circular Glass Icon Button | `src/components/icon_button.blood` (`glass_icon_button`) | `View.stack` + `View.button_box` (zero-size font label) + `View.decorative` | `focus_for: action_id`, accessible label | Uses raw `ui.Style` wrapper inside component |
| Text / Search Input | `src/components/search_input.blood` (`search_input_bar`) | `View.field` + `View.hover_within` + `View.on_click` + `focus_for` | Native text editing, caret (`caret_ink`), IME | `UT-11` (no `focus_within` style or non-Tabbable wrapper click) |
| Toggle Switch | `src/components/switch.blood` (`themed_switch`) | `ui.kit.REGULAR_SWITCH` geometry + `View.spring(..., motion.SNAP)` + `View.describe_switch` | Switch role, click toggle, spring thumb | Uses raw `ui.Style` inside component (`UT-6`) |
| Select Trigger / Popover / Sheet | `src/components/select.blood` (`themed_select_*`) | `View.open_row` / `open_scroll` + `blocking_scrim` + `open_bottom_sheet_shell` | `ui.SELECTABLE`, `ui.SELECTED`, `describe_click_label`, `Escape` dismiss | `UT-6` (`ui.kit.select` is binary `.Dark/.Light`, no anchor rect) |
| Accordion (TOML Guide) | `src/screens/settings.blood` + `app_state.blood` | `ui.kit.AccordionState` | Headless single-item toggle FSM | `AccordionState` currently stored in `logic/app/app_state.blood` |
| Toast Queue & Pill | `src/components/toast.blood` + `app_state.blood` | `ui.kit.ToastQueue` + `ui.kit.ToastTone` | Auto-dismiss TTL, click action | `ToastQueue` currently stored in `logic/app/app_state.blood` |
| Reader Scrubber | `src/screens/reader.blood` + `logic/reader/viewport.blood` | `ui.kit.SliderSpec`, `ui.kit.slider_ratio`, `ui.kit.slider_from_ratio`, `View.on_drag` | RTL mirroring, drag & click | `viewport.blood` (domain) imports `ui.kit` |
| Sliding Pill / Tab / Dock Bar | `src/ui/shells/pill_bar.blood` (`open_sliding_pill_bar`) + `src/ui/widgets/tab_bar.blood` (`tab_bar`) + `src/ui/widgets/bottom_nav.blood` (`bottom_nav`) | `View.open_stack` + `View.open_grid` + `View.spring(..., motion.LEAD/TRAIL)` | Equal `fr(1)` centered `h: .Fill` slots, `PILL_BAR_PAD = SPACE_4`, `PILL_CELL_PAD_X = SPACE_2`, caller-owned node IDs, `>= TOUCH_MIN` on `bottom_nav` | `UT-6` (`ui.kit.tabs`/`segments` only accept binary `.Dark/.Light`) |
| Popover Anchor Helper | `src/ui/widgets/popover_anchor.blood` (`measure_popover_anchor`, `clamp_popover_anchor`) | `Scene.rect_of(root_id)` / `Scene.rect_of(trig_id)` | Shared trigger-relative anchoring & viewport clamping used by `loop.blood` and `run_gallery()` | `UT-6` (no element-anchored popover in `ui.kit.popover`) |
| Generic Nav Descriptor | `src/ui/icons/icons.blood` (`ShellNavIcon`, `ShellNavItem`, `TabIcon`) | `View.canvas_static` | One-way dependency shared by `bottom_nav`, desktop `Sidebar`, and tablet `Drawer` | `UT-6` (Linux `v.system_symbol` falls back to Unicode glyphs) |
| Blocking Scrim | `src/components/scrim.blood` (`blocking_scrim`) | `View.open_row` (`overlay: true, blocks_input: true`) + `View.on_click` | Outside-click dismiss | Raw `ui.Color.srgb(0,0,0,alpha)` literal at line 15 |
| Modal & Bottom Sheet Shells | `src/components/modal.blood` (`open_modal_shell`, `open_bottom_sheet_shell`) | `View.open_stack` + `blocking_scrim` + `View.key(.Escape)` + `View.describe_dialog` | Dialog role, `Escape` & scrim dismiss | Inline spacing literals (`12`, `16`, `64`) |
| Confirm Modal | `src/components/confirm_modal.blood` | `open_modal_shell` + `primary_cta` / `danger_btn_style` | Confirmation gate for destructive actions | `btn_h = 38pt` (differs from `34/36/40pt`) |
| Help Modal | `src/components/help_modal.blood` | `open_modal_shell` + `View.open_scroll` + `keycap_chip` | Scrollable single-source shortcut table | `btn_h = 34pt` (differs from `36/38/40pt`) |
| Hairline Row | `src/components/hairline_row.blood` (`open_hairline_row*`) | `View.open_col` + `View.open_row` + `1pt` divider rect | `ui.SELECTABLE`/`SELECTED`, `describe_click_label` | Clean; keep in `app-ui` |
| Vector Icons | `src/components/icons.blood` | `View.canvas_static` (`Ctx.line`, `Ctx.arc`) | Single-stroke crisp icons tinted by ink token | `UT-6` (Linux `v.system_symbol` falls back to Unicode glyphs); currently imports `NavDest` & `SettingsTab`! |
| Keycap Chip | `src/components/keycap.blood` | `View.label_styled` + `keycap_style` | Monospace key legend | Clean; keep in `app-ui` |
| Badge (Unread / Done) | `src/components/badge.blood` | `View.label_styled` + `unread_badge_style` | Tabular unread counter | Clean; keep in `app-ui` |
| Progress Bar | `src/components/progress_bar.blood` | `View.open_row` + gradient fill rect | Clamped `[0, 1]` | Clean; keep in `app-ui` |
| Warning Banner | `src/components/banner.blood` | `View.open_row` + `warning_banner` | Dismissible inline warning | Uses inline `ui.Style` + `ui.Color.scale_alpha` |
| Empty State | `src/components/empty_state.blood` | `View.open_col` + `primary_cta` | Centered CTA | Uses inline `ui.Style` for title/body |
| Brand Mark | `src/components/brand_mark.blood` | `View.open_row` + `icon_shiro_mark` | Brand emblem tile | Layer 5 domain component |
| Cover Frame / Card | `src/components/cover_frame.blood`, `cover_card.blood` | `View.open_stack` + `View.image` + `View.hover_within` + `unread_badge` | 2:3 squircle, shared-element key, selection ring | Layer 5 domain component; raw `ui.Style`/`ui.Gradient` inside |
| Continue Card | `src/components/continue_card.blood` | `View.open_row` + `cover_frame` + `progress_bar` | 2:3 thumb + 2-line title + bar | Layer 5 domain component; raw `ui.Style` inside |
| Adaptive Shell | `src/shell/frame.blood` (`shell_frame`) | `View.open_stack` + `View.spring("rail-open", motion.REFLOW)` + `open_sliding_pill_bar` + `search_input_bar` | 3-tier rail (`>=1180`) / drawer (`640–1179`) / dock (`<640`) | Mixes layout shell with `NavDest` domain counts |
| Command Palette | `src/shell/command_palette.blood` | `open_modal_shell` + `search_input_bar` + `open_hairline_row` + `pkg/fuzzy` | `Ctrl+K`, arrow nav, `Escape` | Calls `pkg/fuzzy` directly inside UI shell |
| Scroll Containers | All screens & sidebar rail | `View.open_scroll` + `Style { overscroll: .Stretch }` | Stretch overscroll | `UT-2` (Wayland momentum), `UT-9` (no programmatic scroll), `UT-10` (no scrollbar widget) |
| Native File/Folder Picker | `src/platform/linux_portal.blood` | `ui.desktop.open_files` (macOS/Win) + XDG portal (Linux) | Native OS dialogs | `UT-1` (`anomalyco/blood#171`) |

---

## 2. Layer Classification (Target 6-Layer UI Hierarchy)

### Layer 1 & 2 — Tokens & Semantic Themes (`app-ui/tokens/`, `app-ui/theme/`)
- `src/theme/tokens.blood` — Tier 1 primitives (`MAX_FROSTED`, `FROST_*`, `BP_*`, spacing scale, radii, fonts) + Tier 2 `ThemePalette` contract + WCAG `relative_luminance` / `contrast_ratio` (`pkg/color`).
- `src/theme/presets.blood` — Built-in semantic mappings: **Blood**, **Gruvbox**, **Tokyo Night**, **Pink Bliss**.
- `src/theme/styles.blood` — Derived `ui.Style` builders (move all component-private inline `ui.Style` blocks here / Tier 3 internal helpers).
- `src/theme/toml_loader.blood` — **Split needed in Phase 2:** pure `parse_custom_theme` + `color_from_hex` / `hex_of_color` stay pure (`app-ui`/`app-core`); `discover_custom_themes` (`std.sys.Fs`) moves to `app-host`.
- `src/theme/adaptive.blood` — `pkg/kmeans` + `pkg/color` adaptive backdrop extractor (keep pure math; run on worker thread in `app-host` / `app-link`).

### Layer 3 — Atomic Widgets (`app-ui/widgets/`) — Zero Domain Knowledge
`button.blood`, `icon_button.blood`, `scrim.blood`, `keycap.blood`, `badge.blood`, `progress_bar.blood`, `switch.blood`, `select.blood`, `toast.blood`, `banner.blood`, `empty_state.blood`, `hairline_row.blood`, `search_input.blood`, `popover_anchor.blood`, `icons.blood` *(remove `NavDest`/`SettingsTab` dispatchers to Layer 5!)*.

### Layer 4 — Layout Shells (`app-ui/shells/`) — Slot-Owned Sizing
`modal.blood` (`open_modal_shell`, `open_bottom_sheet_shell`), `pill_bar.blood` (`open_sliding_pill_bar`), `shell/frame.blood` (split domain nav metadata out of generic `AppShell` / `Sidebar` / `Drawer` / `BottomDock` frame).

### Layer 5 — Domain Components (`app/components/`)
`brand_mark.blood`, `cover_frame.blood`, `cover_card.blood`, `continue_card.blood`, `confirm_modal.blood`, `help_modal.blood`, `shell/command_palette.blood` *(fuzzy ranking logic moves out to `app-core` / `app-link`)*. Also host `nav_dest_icon` / `settings_tab_icon` wrappers moved out of `icons.blood`.

### Layer 6 — Thin Screens (`app/screens/`)
`library.blood`, `continue.blood`, `collections.blood`, `detail.blood`, `reader.blood` *(bespoke viewport stage)*, `settings.blood`.

---

## 3. Token Audit & Collapse Proposal (Phase 3 Input)

### 3.1 Colors & Raw Style Structs
- **Color literals outside `src/theme/`:** **1 total** — `src/components/scrim.blood:15` (`ui.Color.srgb(0u8, 0u8, 0u8, alpha)`). Move into Tier 2 semantic `bg.scrim` token in `ThemePalette` / `styles.blood`.
- **Inline `ui.Style` / `ui.Font` / `ui.Gradient` / `ui.Color` in `src/screens/` & `src/shell/`:** **0** (already enforced by `./scripts/check_screen_styles.sh`).
- **Inline `ui.Style` / `ui.Font` / `ui.Gradient` in `src/components/`:** Found in 10 files (`banner`, `continue_card`, `cover_card`, `cover_frame`, `empty_state`, `icon_button`, `scrim`, `select`, `switch`, `toast`). Consolidate into `app-ui` Tier 3 style helpers during Phase 3.

### 3.2 Radii Audit
**0 raw numeric radius literals** outside `src/theme/`! Every UI file already uses named tokens:
`RADIUS_CARD` (11x), `RADIUS_PILL` (6x), `RADIUS_SLAB` (3x), `RADIUS_KEYCAP` (2x), `RADIUS_SHEET` (2x), `RADIUS_MODAL` (2x), `RADIUS_BRAND_MARK` (1x), `RADIUS_COVER` (1x).
- **Phase 3 addition:** Add the canonical concentric inner radius helper: `inner_radius(outer, inset) = max(0, outer - inset)`.

### 3.3 Typography Audit
Every UI file uses `FONT_*` tokens (no raw `size_pt:` literals in screens/shell):
`FONT_META` (72x, 12pt), `FONT_BODY` (49x, 14pt), `FONT_SECTION_TITLE` (18x, 17pt), `FONT_PAGE_TITLE` (10x, 24pt), `FONT_CARD_TITLE` (5x, 14pt — identical to `FONT_BODY`), `FONT_KEYCAP` (2x, 11pt), `FONT_DISPLAY` (2x, 34pt), `FONT_TAB_MOBILE` (2x, 10pt), `FONT_DISPLAY_MOBILE` (1x, 26pt).

### 3.4 Spacing, Padding & Gap Audit → Collapsed Tier 1 Scale
Observed raw numeric literals across `src/components/`, `src/shell/`, and `src/screens/`:

| Raw Value | Occurrences | Breakdown | Collapsed Tier 1 Token |
| :--- | :---: | :--- | :--- |
| `0.0pt` | 74 | Insets:38, gap:10, L:8, R:8, bottom:5, min_w:4, top:1 | `SPACE_0 = 0.0` |
| `2.0pt` | 10 | Insets:2, bottom:4, gap:4 | `SPACE_2 = 2.0` |
| `3.0pt` | 8 | gap:8 | **→ `SPACE_4 = 4.0`** *(or `SPACE_2` for hairline optical tight gaps)* |
| `4.0pt` | 7 | Insets:3, gap:3, bottom:1 | `SPACE_4 = 4.0` |
| `5.0pt` | 1 | gap:1 | **→ `SPACE_4 = 4.0`** |
| `6.0pt` | 13 | gap:10, Insets:3 | **→ `SPACE_8 = 8.0`** *(or `SPACE_4` where compact)* |
| `8.0pt` | 29 | gap:18, Insets:10, top:1 | `SPACE_8 = 8.0` |
| `10.0pt` | 32 | gap:27, Insets:5 | **→ `SPACE_12 = 12.0`** *(dense control gap)* |
| `12.0pt` | 36 | Insets:20, gap:13, L:1, R:1, bottom:1 | `SPACE_12 = 12.0` |
| `14.0pt` | 8 | Insets:4, gap:2, top:2 | **→ `SPACE_12` or `SPACE_16`** *(keep `GRID_GAP_MOBILE = 14` only if visually locked in `DESIGN.md`)* |
| `16.0pt` | 19 | Insets:6, gap:5, L:3, R:2, bottom:2, top:1 | `SPACE_16 = 16.0` |
| `18.0pt` | 2 | Insets:1, gap:1 | **→ `SPACE_16 = 16.0`** |
| `20.0pt` | 1 | gap:1 | **→ `SPACE_24 = 24.0`** *(grid gap uses `GRID_GAP` semantic token)* |
| `24.0pt` | 5 | gap:3, Insets:2 | `SPACE_24 = 24.0` |
| `36 / 44 / 52 / 56` | 12 | `min_h` across rows/controls | **→ Tier 3 component tokens below** |
| `440 / 560 / 620` | 4 | Modal / container `max_w` | **→ Tier 3 `dialog.max_width` / `layout.max_width`** |

### 3.5 Button, Icon-Button & Row Height Fragmentation → Collapsed Tier 3 Tokens
Current desktop/tablet heights vary across files (phone already locks cleanly to `TOUCH_MIN = 44pt`):

| Pattern | Current Values (Desktop / Phone) | Where Used | Target Tier 3 Token |
| :--- | :--- | :--- | :--- |
| Text action buttons | `34pt` (`help_modal`), `36pt` (`library`, `settings`, `reader` ctrl), `38pt` (`confirm_modal`, `detail`), `40pt` (`reader` HUD pill) / `44pt` phone | Modals, Library, Settings, Detail, Reader | **`button.compact` (`34pt`/`44pt`)**, **`button.regular` (`36pt`/`44pt`)** *(or `38pt` — decide in Phase 3)* |
| Chrome / icon buttons | `38pt` (`reader` scrubber chevrons), `40pt` (`reader` HUD pill), `44pt` (`frame` topbar/sidebar/drawer, `detail` back & ultra-narrow more) | Shell topbar, Detail back/more, Reader HUD | **`button.chrome` (`40pt` or `44pt` desktop / `44pt` phone)** |
| List / menu rows | `34–36pt` (`select`, `help_modal`), `42pt` (`command_palette`), `52pt` (`detail` volume desktop), `56pt` (`detail` volume phone, settings rows) | Popovers, Palette, Detail, Settings | **`row.compact` (`36pt`/`44pt`)**, **`row.regular` (`52pt`/`56pt`)** |
| Rail width doc drift | `224pt` (`src/theme/tokens.blood` `RAIL_W`, `DESIGN.md`) vs `256pt` (stale mention in root `AGENTS.md`) | Desktop sidebar rail | **Reconcile doc to `RAIL_W = 224.0`** |
