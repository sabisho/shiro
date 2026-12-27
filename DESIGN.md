---
name: shiro
description: Offline-first, GPU-rendered manga reader built on Blood's official pkg/ui framework — borderless 2:3 cover gallery, unified smoked-glass floating chrome, 3-tier desktop-to-mobile adaptive shell, TOML custom themes, and adaptive series backdrops.
colors:
  blood-void: "#0D0D0D"
  blood-ember: "#141012"
  chrome-glass: "rgba(36, 28, 31, 0.84)"
  chrome-glass-bottom: "rgba(17, 14, 16, 0.82)"
  chrome-fallback: "rgba(20, 16, 18, 0.94)"
  chrome-rim: "rgba(230, 228, 224, 0.15)"
  chrome-spec: "rgba(255, 255, 255, 0.24)"
  surface-active: "rgba(220, 31, 58, 0.20)"
  active-rim: "rgba(255, 92, 112, 0.34)"
  hairline: "rgba(230, 228, 224, 0.10)"
  menu-bg: "#1A1819"
  focus-ring: "#FF4258"
  focus-halo: "rgba(255, 66, 88, 0.28)"
  accent-primary: "#C01933"
  accent-secondary: "#D92640"
  accent-glow: "#DC1F3A"
  accent-glow-hi: "#FF4258"
  accent-highlight: "#D8C496"
  ink-primary: "#E6E4E0"
  ink-secondary: "rgba(230, 228, 224, 0.84)"
  ink-muted: "rgba(230, 228, 224, 0.72)"
  dot-reading: "#FF5C70"
  status-complete: "#7FA67C"
  status-complete-ink: "#0D140E"
  status-warning: "#D8C496"
  danger-ink: "#FF7B8C"
  danger-bg: "rgba(255, 123, 140, 0.14)"
  danger-border: "rgba(255, 123, 140, 0.45)"
  reader-backdrop: "#0A0A0A"
typography:
  display-title:
    fontFamily: "System UI Sans, Noto Sans JP, Noto Sans KR, Noto Sans SC, sans-serif"
    fontSize: "34pt"
    fontWeight: 700
    lineHeight: 1.12
    letterSpacing: "-0.03em"
  display-mobile:
    fontFamily: "System UI Sans, Noto Sans JP, Noto Sans KR, Noto Sans SC, sans-serif"
    fontSize: "26pt"
    fontWeight: 700
    lineHeight: 1.12
    letterSpacing: "-0.025em"
  page-title:
    fontFamily: "System UI Sans, Noto Sans JP, Noto Sans KR, Noto Sans SC, sans-serif"
    fontSize: "24pt"
    fontWeight: 700
    lineHeight: 1.15
    letterSpacing: "-0.025em"
  section-title:
    fontFamily: "System UI Sans, Noto Sans JP, Noto Sans KR, Noto Sans SC, sans-serif"
    fontSize: "17pt"
    fontWeight: 600
    lineHeight: 1.25
    letterSpacing: "-0.015em"
  card-title:
    fontFamily: "System UI Sans, Noto Sans JP, Noto Sans KR, Noto Sans SC, sans-serif"
    fontSize: "14pt"
    fontWeight: 600
    lineHeight: 1.3
    letterSpacing: "-0.01em"
  body:
    fontFamily: "System UI Sans, Noto Sans JP, Noto Sans KR, Noto Sans SC, sans-serif"
    fontSize: "14pt"
    fontWeight: 400
    lineHeight: 1.45
    letterSpacing: "0em"
  meta-tabular:
    fontFamily: "System UI Sans, Noto Sans JP, Noto Sans KR, Noto Sans SC, sans-serif"
    fontSize: "12pt"
    fontWeight: 500
    lineHeight: 1.25
    letterSpacing: "0.01em"
    fontFeature: "tnum"
  keycap:
    fontFamily: "System UI Mono, JetBrains Mono, monospace"
    fontSize: "11pt"
    fontWeight: 600
    lineHeight: 1.1
    letterSpacing: "0.02em"
rounded:
  cover: "10pt"
  card: "14pt"
  modal: "18pt"
  sheet: "20pt"
  slab: "22pt"
  pill: "999pt"
  brand-mark: "8pt"
  keycap: "6pt"
spacing:
  page-pad: "24pt"
  page-pad-mobile: "16pt"
  grid-gap: "20pt"
  grid-gap-mobile: "14pt"
  rail-w: "224pt"
  rail-inset: "14pt"
  drawer-inset: "12pt"
  topbar-h: "48pt"
  bottom-nav-h: "64pt"
  settings-tab-h: "56pt"
  settings-tab-h-mobile: "62pt"
  touch-min: "44pt"
components:
  floating-bar:
    backgroundColor: "{colors.chrome-glass}"
    textColor: "{colors.ink-primary}"
    rounded: "{rounded.pill}"
    height: "{spacing.topbar-h}"
  floating-slab:
    backgroundColor: "{colors.chrome-glass}"
    textColor: "{colors.ink-primary}"
    rounded: "{rounded.slab}"
    padding: "24pt"
  primary-button:
    backgroundColor: "{colors.accent-primary}"
    textColor: "#FFFFFF"
    rounded: "{rounded.pill}"
    padding: "10pt 20pt"
  ghost-button:
    textColor: "{colors.ink-secondary}"
    rounded: "{rounded.pill}"
    padding: "8pt 12pt"
  danger-button:
    backgroundColor: "{colors.danger-bg}"
    textColor: "{colors.danger-ink}"
    rounded: "{rounded.pill}"
    padding: "9pt 16pt"
  cover-art:
    backgroundColor: "{colors.blood-ember}"
    rounded: "{rounded.cover}"
  modal-surface:
    backgroundColor: "{colors.chrome-glass}"
    textColor: "{colors.ink-primary}"
    rounded: "{rounded.modal}"
    padding: "20pt"
  menu-surface:
    backgroundColor: "{colors.menu-bg}"
    textColor: "{colors.ink-primary}"
    rounded: "{rounded.card}"
    padding: "8pt"
---

# Design System: shiro

## Overview

**Creative North Star: "Quiet Gallery, Floating Glass"**

shiro strips chrome away so manga art commands every viewport. Borderless 2:3 squircle covers float directly on a calm, matte obsidian-to-ember canvas, carrying no permanent borders, stickers, or glass boxes. Floating frosted smoked glass belongs exclusively to transient or structural chrome — the collapsible desktop navigation rail, inline search capsule, circular expand/menu triggers, tablet drawer, phone bottom dock, Settings pill bar and active section card, Reader auto-hiding HUD, modals, and toasts.

The default visual world is **Blood** (dark obsidian-to-ember void with crimson accents and bone-white ink), paired with three built-in WCAG AA presets (**Gruvbox**, **Tokyo Night**, and light-mode **Pink Bliss**) plus user-supplied `~/.config/shiro/themes/*.toml` themes. All tokens live in `src/theme/theme.blood`, built-in presets in `src/theme/presets.blood`, and zero-allocation `ui.Style` builders in `src/theme/styles.blood`.

**Key Characteristics:**
- Borderless 2:3 squircle cover art floating directly on the matte theme canvas with quiet unread badges (only when > 0) and 2-line CJK-safe titles.
- One unified smoked-glass material (`frost_strength: 0.84`, clamped `0.68–0.96`) with a 2-stop vertical gradient fill, optical `ui.GlassRim`, and non-blocking overlays (`blocks_input: false`).
- 3-tier adaptive shell across Desktop (`>= 1180pt`), Tablet (`640–1179pt`), and Phone (`< 640pt`) with `0pt` full sidebar collapse on desktop.
- 4 built-in WCAG AA themes (Blood, Gruvbox, Tokyo Night, Pink Bliss) plus custom `.toml` themes with automatic contrast-safe fallback to Blood.
- Adaptive Series Detail backdrop extracted from cover art (`src/theme/adaptive.blood`); Reader canvas remains pure matte theme backdrop.

## Colors

The default **Blood** palette balances deep matte obsidian neutrals with high-contrast crimson actions and warm parchment highlights, holding WCAG AA (`>= 4.5:1`) contrast across both frosted macOS surfaces and untinted Windows/Linux fallback fills.

### Primary, Secondary & Tertiary
- **Blood Crimson** (`#C01933`) & **Crimson Pulse** (`#D92640`): Horizontal gradient on primary pill CTAs (`Continue`, `Add Folder`, `Browse Library`) paired with pure white ink (`#FFFFFF`).
- **Crimson Glow** (`#DC1F3A`) & **Crimson Glow High** (`#FF4258`): Non-text reading progress bars, scrubber fills, and active switch tracks.
- **Parchment Gold** (`#D8C496`): Secondary highlight for active nav icons, collection counts, warning text, and shortcut accents.

### Neutrals & Unified Glass Surfaces
- **Blood Void** (`#0D0D0D`) → **Blood Ember** (`#141012`): Axis-aligned vertical matte canvas backdrop across Library, Continue, Collections, and Settings.
- **Reader Backdrop** (`#0A0A0A`): Pure matte reading stage with zero adaptive tint.
- **Floating Chrome Glass** (`rgba(36, 28, 31, 0.84)`) → **Chrome Glass Bottom** (`rgba(17, 14, 16, 0.82)`): 2-stop vertical smoked-glass fill across every floating slab and capsule (`ThemePalette.glass_surface` / `glass_pill`).
- **Chrome Fallback** (`rgba(20, 16, 18, 0.94)`): Solid contrast anchor verified against `ink_primary` (`>= 4.5:1`) for platforms without backdrop blur.
- **Chrome Rim** (`rgba(230, 228, 224, 0.15)`) & **Chrome Spec** (`rgba(255, 255, 255, 0.24)`): 1pt structural glass border and specular edge sheen.
- **Bone White** (`#E6E4E0`), **Bone Secondary** (`rgba(230, 228, 224, 0.84)`), **Bone Muted** (`rgba(230, 228, 224, 0.72)`): Text hierarchy calibrated for AA legibility on glass and matte canvas.
- **Hairline** (`rgba(230, 228, 224, 0.10)`): Flat 1pt dividers on `Collections & Folders`, `Series Detail` volume rows, and `Settings` rows.
- **Menu Surface** (`#1A1819` with `#E6E4E0` ink): Dedicated non-glass overflow menu and dropdown surface (`ThemePalette.menu_surface_style`).

### Semantic, Selection & Focus
- **Active Selection Tint** (`rgba(220, 31, 58, 0.20)`) & **Active Rim** (`rgba(255, 92, 112, 0.34)`): Non-frosted sliding plate inside navigation rails, bottom dock, and Settings tab bar.
- **Focus Ring** (`#FF4258`) & **Focus Halo** (`rgba(255, 66, 88, 0.28)`): Keyboard selection borders (`h/j/k/l`), caret ink, and `focus_for` accessibility focus.
- **Complete Sage** (`#7FA67C` with `#0D140E` ink), **Reading Dot** (`#FF5C70`), **Warning Parchment** (`#D8C496`), and **Danger Coral** (`#FF7B8C` on `rgba(255, 123, 140, 0.14)` fill / `0.45` border).

### Built-in Theme Presets (`src/theme/presets.blood`)
- **Blood** *(default dark)*: `#0D0D0D → #141012` canvas, `#C01933 → #D92640` accent, `rgba(36,28,31,0.84) → rgba(17,14,16,0.82)` glass.
- **Gruvbox** *(warm dark)*: `#1D2021 → #282828` canvas, `#FE8019 → #FABD2F` accent, `rgba(44,40,36,0.86) → rgba(27,29,30,0.84)` glass.
- **Tokyo Night** *(cool dark)*: `#16161E → #1A1B26` canvas, `#7AA2F7 → #BB9AF7` accent, `rgba(30,33,48,0.86) → rgba(20,22,32,0.84)` glass.
- **Pink Bliss** *(pastel light)*: `#FFE8E6 → #FBEAF4` canvas, `#B81D64 → #CC2B74` accent, `rgba(255,255,255,0.88) → rgba(255,238,246,0.84)` glass, `#341A29` ink.

### Named Rules
**The Artwork First Rule.** Cover art and manga pages carry zero tint, blur, stickers, or gradient badges at rest.
**The Tokenized Theme Rule.** Every color, border, scrim, option background, menu surface, and focus ring reads from `ThemePalette` (zero hardcoded hex literals in views).

## Typography

shiro uses the platform system UI sans with CJK fallbacks (`Noto Sans JP`, `Noto Sans KR`, `Noto Sans SC`) for crisp Japanese, Korean, Chinese, and Latin titles, paired with a monospace face for shortcut keycaps. All numeric counts, page ratios, and volume progress strings use tabular numerals (`tnum`).

### Hierarchy
- **Display Title** (Bold 700, `34pt` desktop / `26pt` phone / `22pt` ultra-narrow `< 380pt`, line-height `1.12`): Unabridged fluid hero title on Series Detail.
- **Page Title** (Bold 700, `24pt`, line-height `1.15`): Top-level view titles (`Library`, `Continue Reading`, `Collections & Folders`, `Settings`).
- **Section Title** (Semibold 600, `17pt`, line-height `1.25`): Brand wordmark, Settings card headers, and dialog titles.
- **Card Title** (Semibold 600, `14pt`, line-height `1.3`): 2-line clamped cover card and continue-card titles (`overflow-wrap: anywhere`).
- **Body** (Regular 400, `14pt`, line-height `1.45`): Summaries, row labels, search input, and modal descriptions.
- **Meta Tabular** (Medium 500, `12pt`, line-height `1.25`, `tnum`): Chapter progress (`21 / 41`), live folder counts, reader page counters, and Settings subtitles.
- **Keycap** (Semibold 600, `11pt`, line-height `1.1`, monospace): Shortcut chips (`/`, `Ctrl+K`, `Esc`).

## Layout

Three adaptive viewport tiers govern navigation and reading layout, anchored around canonical `1180pt` and `640pt` breakpoints defined in `src/theme/theme.blood`:

- **Desktop (`>= 1180pt`):** Inset floating smoked-glass rail (`224pt` wide, `14pt` outer inset) collapsing completely to `0pt` via `v.spring("rail-open", ..., motion.REFLOW)` (`[` shortcut), revealing a floating circular top-bar expand pill (`POP`) on every route. Inline editable search bar (`48pt` tall) sits top-right on Library, Continue, and Collections.
- **Tablet / Split (`640–1179pt`):** Circular floating Menu button opens a horizontally sliding inset glass drawer (`12pt` inset, `motion.GLIDE`) with scrim-click dismiss and `Esc` exit. Reader Spread toggle remains visible (defaults Single `< 900pt`, Spread `>= 900pt`).
- **Phone / Narrow (`< 640pt`):** Floating smoked-glass bottom dock (`64pt` tall, `12pt` inset) with 4 destinations (`Library · Continue · Browse · Settings`) and `>= 44×44pt` touch targets. Reader forces Single Page and hides the Spread toggle.

**Spacing Rhythm:** `24pt` page padding (`16pt` phone), `20pt` grid gap (`14pt` phone), `56pt` Settings pill bar (`62pt` phone), and `44pt` minimum touch target on compact viewports.

**Virtualization & Scale:** Library grid (`src/views/library.blood`) and Webtoon scroll mode (`src/views/reader.blood`) emit only visible rows plus overscan buffers using `Scene.scroll_of(...)`.

## Elevation & Depth

All floating chrome shares one smoked-glass material (`frost_strength: 0.84`, `ui.Glass.Surface` / `.Pill`, `ui.GlassRim`, `overlay: true`, `blocks_input: false` on non-modal layers). Cross-platform note: macOS Metal blurs up to `MAX_FROSTED = 8` `QUAD_FROST` quads per frame (`pkg/ui/mac/metal_mac.m`); Windows and Linux WGSL render tinted rim-lit glass without backdrop blur, so AA contrast is verified directly against `glass_fallback`.

### Shadow Vocabulary
- **Slab Float:** `shadow_blur: 24pt`, `shadow_dy: 10pt`, `shadow_alpha: 0.34` (`0.14` light) — rail, drawer, Settings card, modals.
- **Pill Float:** `shadow_blur: 18pt`, `shadow_dy: 6pt`, `shadow_alpha: 0.34` (`0.14` light) — search bar, circular triggers, bottom dock, Settings tab bar, Reader HUD.
- **Sliding Plate:** `shadow_blur: 10pt`, `shadow_dy: 3pt`, `shadow_alpha: 0.22` (`0.08` light) — non-frosted active selection plate.
- **Cover Lift:** Rest `shadow_blur: 18pt / dy: 8pt`; hover interpolates up to `30pt / dy: 12pt` (`shadow_alpha + 0.10`) via `motion.SWIFT`.
- **Menu Surface:** `shadow_blur: 16pt`, `shadow_dy: 6pt` — non-frosted overflow menu and dropdown overlays.
- **Primary CTA:** `shadow_blur: 14pt`, `shadow_dy: 4pt`, `shadow_alpha: 0.28` (`0.16` light).

### Named Rules
**The Floating-Only Glass Rule.** Never stack frosted glass inside frosted glass. Glass belongs strictly on floating navigation, overlays, HUD, modals, and the active Settings card. `Collections & Folders`, `Series Detail` volume rows, Quick Switcher results, and Folder Picker rows stay flat `1pt` hairline rules.

## Shapes

- **Squircle (`RADIUS_COVER = 10pt`):** Manga cover jackets and thumbnails.
- **Squircle (`RADIUS_CARD = 14pt`):** Menu surfaces, warning banners, inline code samples, and row hover highlights.
- **Squircle (`RADIUS_MODAL = 18pt`):** Shared `open_modal_shell` dialogs (`detail` confirm, `settings` confirm, Quick Switcher, Folder Picker, shortcuts help).
- **Squircle (`RADIUS_SLAB = 22pt`):** Floating sidebar rail, tablet drawer, and active Settings card.
- **Capsule (`RADIUS_PILL = 999pt`):** Search bar, Settings tab bar, bottom dock, primary/ghost/danger buttons, active selection plates, switches, and toasts.
- **Circle:** Top-bar expand-rail, tablet menu, Series Detail back chevron, and Reader HUD icon buttons.
- **Brand Mark (`8pt`) & Keycap (`6pt`):** `白` brand tile and monospace shortcut chips.

## Components

Every component lives in `src/components/` or `src/views/` and consumes `ThemePalette` + `ui.motion.*` exclusively.

- **Shell Navigation (`src/views/shell.blood`):** Single stable inner rail tree with `Library / Status / Collections & Folders` groups above a pinned `Settings` footer; `LEAD`/`TRAIL` spring-driven sliding selection plate (`sliding_plate_style`, never paired with `Style.transition`); crisp single-stroke vector icons from `src/components/icons.blood`.
- **Inline Search Capsule (`src/views/shell.blood`):** `48pt` floating `.glass-pill` with inline editable `v.field` filtering Library directly (`search_series_fuzzy`), `focus_ring` caret, and separate `Ctrl+K` Quick Switcher trigger (hidden on Phone).
- **Cover Card (`src/components/cover_card.blood`):** Borderless 2:3 squircle tile with `hover_within` `-3pt` lift (`motion.SWIFT`), `pressed_opacity: 0.92`, keyboard selection ring (`focus_ring`), staggered `fade_enter` arrival, `describe_click_label`, `focus_for`, optional unread badge, 2-line title clamp, and tabular progress line.
- **Continue Card (`src/components/continue_card.blood`):** Borderless 2:3 focal cover with `enable_shared: true` for the `series-cover-${id}` `MORPH` handoff into Series Detail, plus inline progress bar.
- **Primary, Ghost & Danger Buttons (`src/theme/styles.blood`):** Capsule buttons with exact hover/pressed color tokens; destructive buttons always route through confirmation dialogs.
- **Settings Pill Bar & Active Card (`src/views/settings.blood`):** Persistent full-width 4-tab `.glass-pill` bar (`Appearance · Reader · Library · Shortcuts` — no `All` tab) with `LEAD`/`TRAIL` sliding plate (1:1 hover/active plate bounds at every breakpoint, `h: .Fill` inside both `open_grid` tab bar and Phone bottom dock) above one stable unkeyed `.glass-slab` card (zero unmount flash or vertical jitter). Appearance uses a cohesive `themed_select` dropdown + 4 theme swatch dots + collapsible `.toml` guide with **Copy** button; Reader standardizes `Default Layout`, `Image Scaling`, and `Page Turn & Prefetch` on the same `themed_select` dropdowns (stacking vertically on Phone) alongside RTL, cover offset, and auto-hide HUD; Library exposes Rescan, Add Folder (native Finder/Explorer → Linux XDG portal → built-in `folder_picker` fallback), live counts, auto-scan, group folders, ComicInfo, Supported Formats (`CBZ · ZIP · PNG · JPEG · WebP (AVIF & JXL warn in v1)`), and Thumbnail Cache clear; Shortcuts uses a 2-column desktop grid + **Reset Prefs**.
- **Top Toast Pill (`src/components/glass.blood`):** Floating non-modal capsule anchored at the top (`top-center` on Phone, `top-right` on Tablet/Desktop, clear of top bar / expand pill / Reader HUD) so notifications never obscure the Phone bottom dock or Reader scrubber.
- **Shared Modal Shell (`src/components/glass.blood`):** `open_modal_shell` provides a blocking scrim with scrim-click dismiss, `Escape` handling, `describe_dialog()`, and `MORPH` entrance (`scale: 0.95 → 1.0`, `enter_dy: 10pt`). Used by Quick Switcher (`src/views/switcher.blood`), Folder Picker (`src/components/folder_picker.blood`, auto-fallback on Linux when no system portal is available), Detail/Settings confirms, and Help modal.
- **Reader Stage & HUD (`src/views/reader.blood`):** Pure matte reading stage with keyed page-turn (`turn_dir`) and `mode_rev` transitions, interactive RTL-mirrored `v.on_drag` scrubber, vector icon HUD pills, split-truncation title pill (`series_name` ellipses first), and smooth `v.spring("reader-hud", ..., motion.SWIFT)` fade/slide.
- **Flat Hairline Views (`src/views/collections.blood`, `src/views/detail.blood`):** `1pt` hairline rows for Status, Collections, Folders, and Volumes with `describe_click_label`, live counts, and volume subtitles. Detail's overflow menu uses `menu_surface_style()` with an outside-click dismiss scrim.
- **Motion Vocabulary:** Exclusively Blood's named tokens (`INSTANT`, `LEAD`, `TRAIL`, `SWIFT`, `SNAP`, `POP`, `GLIDE`, `MORPH`, `SETTLE`, `REFLOW`). Never combine `View.spring` with `Style.transition`/`Style.animate` on the same node. Animations are locked to `ui.MotionPref.Full` via `scene.prefer(.Full)` (no Motion picker in Settings).
- **Linux Glass Note:** `pkg/ui/linux/shaders.wgsl.inc` (lines `269–358`) implements optical glass rims, Fresnel glow, top-down wash, and `kind == 1` vibrancy hole punches, but has no intra-window backdrop-blur pass (`QUAD_FROST` is macOS Metal only). On Linux, `ThemePalette.glass_surface` and `ThemePalette.glass_pill` uniformly anchor on opaque `glass_fallback` (`alpha: 1.0`, `gradient: .None`) with `glass_rim_spec()` catch-lights so zero text bleeds through any floating chrome, and the Tablet slide-over drawer pairs it with a deeper scrim (`0.58` dark / `0.36` light) until upstream `pkg/ui/linux` adds backdrop blur (tracked in `UPSTREAM_TODOS.md` UT-3).

## Do's and Don'ts

### Do:
- **Do** float `2:3` squircle manga covers borderless on the matte canvas (`RADIUS_COVER = 10pt`, zero box chrome).
- **Do** reserve frosted smoked glass strictly for floating bars, tablet drawer, phone bottom dock, Settings pill bar & active card, Reader HUD, modals, and toasts (`blocks_input: false` on non-modal overlays, `<= 8` simultaneous frosted layers).
- **Do** keep every color, rim, scrim, menu surface, focus ring, radius, spacing, and spring sourced from `src/theme/theme.blood`, `src/theme/presets.blood`, `src/theme/styles.blood`, and `ui.motion.*`.
- **Do** enforce WCAG AA (`>= 4.5:1`) contrast across all 4 built-in themes (including **Pink Bliss** light mode) and untinted `glass_fallback` fills.
- **Do** support all 3 adaptive tiers (`>= 1180pt`, `640–1179pt`, `< 640pt`) with `>= 44×44pt` touch targets, single-page Reader below `640pt`, and `0pt` full sidebar collapse on desktop.
- **Do** gate every irreversible action (Reset Progress, Reset Prefs, Remove folder, Remove series, Mark All Read) behind `open_modal_shell`.
- **Do** mirror the Reader scrubber and turn chevrons in RTL mode and keep volume subtitles/labels readable with split truncation on the title pill.

### Don't:
- **Don't** nest frosted glass inside frosted glass (sliding plates, dropdown menus, list rows, and Settings rows stay flat).
- **Don't** wrap every cover tile or volume row in bordered glowing boxes or stamp stickers (`READING`, `ADAPTIVE GRADIENT`) onto cover art.
- **Don't** hardcode hex literals in views or components outside `src/theme/theme.blood` and `src/theme/presets.blood`.
- **Don't** leak internal package names (`pkg/*`), `SQLite`, raw filesystem paths, or architecture notes into primary UI copy.
- **Don't** combine `View.spring` with `Style.transition`/`Style.animate` on the same node, animate `frost` blur strength, or run idle animations on 1,000+ cover tiles.
- **Don't** force a 2-page spread on `< 640pt` phones or build an in-app color picker (custom themes live in `~/.config/shiro/themes/*.toml`).
