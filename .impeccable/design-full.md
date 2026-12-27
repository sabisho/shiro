---
name: shiro
description: Offline-first, GPU-rendered manga reader built on Blood's official pkg/ui framework — ultra-minimal borderless gallery, floating Liquid Glass chrome, 3-tier desktop-to-mobile adaptive shell, TOML custom themes, and adaptive series backdrops.
colors:
  blood-void: "#0D0D0D"
  blood-ember: "#141012"
  chrome-glass: "rgba(36, 28, 31, 0.84)"
  chrome-rim: "rgba(230, 228, 224, 0.15)"
  focus-ring: "#FF4258"
  accent-primary: "#C01933"
  accent-secondary: "#D92640"
  accent-glow: "#DC1F3A"
  accent-highlight: "#D8C496"
  ink-primary: "#E6E4E0"
  ink-secondary: "rgba(230, 228, 224, 0.84)"
  ink-muted: "rgba(230, 228, 224, 0.72)"
  status-complete: "#7FA67C"
  status-warning: "#D8C496"
  status-error: "#FF7B8C"
  reader-backdrop: "#0A0A0A"
typography:
  display-title:
    fontFamily: "System UI Sans, Noto Sans JP, Noto Sans KR, Noto Sans SC, sans-serif"
    fontSize: "34pt"
    fontWeight: 700
    lineHeight: 1.08
    letterSpacing: "-0.03em"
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
  sheet: "20pt"
  slab: "22pt"
  modal: "18pt"
  pill: "999pt"
  brand-mark: "8pt"
  keycap: "6pt"
spacing:
  page-pad: "24pt"
  page-pad-mobile: "16pt"
  grid-gap: "20pt"
  grid-gap-mobile: "14pt"
  rail-w: "220pt"
  topbar-h: "56pt"
  bottom-nav-h: "64pt"
components:
  floating-bar:
    backgroundColor: "{colors.chrome-glass}"
    textColor: "{colors.ink-primary}"
    rounded: "{rounded.pill}"
    height: "{spacing.topbar-h}"
  primary-button:
    backgroundColor: "{colors.accent-primary}"
    textColor: "#FFFFFF"
    rounded: "{rounded.pill}"
    padding: "10pt 20pt"
  cover-art:
    rounded: "{rounded.cover}"
  modal-surface:
    backgroundColor: "{colors.chrome-glass}"
    textColor: "{colors.ink-primary}"
    rounded: "{rounded.modal}"
    padding: "20pt"
---

<!-- DESIGN SYSTEM v2: shiro — Minimal borderless manga gallery with floating Liquid Glass chrome, 3-tier adaptive layout (wide desktop / split-tablet / phone-vertical), WCAG AA verified tokens across 4 built-in themes + ~/.config/shiro/themes/*.toml, and adaptive cover-art series backdrops. -->

# Design System: shiro

## Overview

**Creative North Star: "Quiet Gallery, Floating Glass"**

`shiro` removes chrome so manga art dominates every viewport. Instead of wrapping every cover and row in glowing glass boxes, `2:3` squircle tankōbon jackets float **borderless** on a calm, matte `blood-lang.org`-inspired obsidian canvas (`#0D0D0D → #141012`). Warm bone ink (`#E6E4E0`), surgical crimson accents (`#C01933 → #D92640` for text-bearing surfaces, `#DC1F3A` for thin progress bars), and restrained parchment-gold highlights (`#D8C496`) deliver industrial calm and crisp readability.

**Liquid Glass (`ui.Glass.Surface`, `ui.Glass.Pill`, `overlay: true, blocks_input: false, frost`) is reserved strictly for floating chrome — unified into one identical glossy optical material across the entire app**: the floating smoked-glass sidebar sheet (inset `14pt` off window edges), the full-width clickable search capsule, the inset floating slide-over drawer, the floating mobile bottom dock, Reader auto-hiding HUD capsules, Quick Switcher & shortcut modals, and status toasts. Zero nested glass boxes, zero developer jargon, zero pill overload.

**Key Characteristics:**
- Borderless `2:3` squircle cover art floating directly on the matte theme canvas — zero outer card soup.
- Floating frosted glass strictly on overlays, HUD, modals, and mobile bottom navigation.
- **3-tier adaptive shell:** Collapsible desktop rail (`>= 1180pt`), slide-over drawer (`640–1179pt`), and thumb-zone bottom bar (`< 640pt`) with `>= 44×44pt` touch targets.
- **4 built-in WCAG AA themes:** **Blood** *(default)*, **Gruvbox**, **Tokyo Night**, and **Pink Bliss** + drop-in **`~/.config/shiro/themes/*.toml`**.
- **Adaptive Series Backdrop:** Contrast-safe dominant-color `ui.Gradient` (`pkg/kmeans` + `pkg/color`) on **Series Detail** — zero stickers, zero technical prose; pure matte inside Reader.

## Colors

### Built-In Themes (WCAG AA `>= 4.5:1` Verified)

| Theme | Kind | Backdrop (`bg_top → bg_bottom`) | Text-Safe Accent Gradient (with Ink) | Non-Text Glow / Bar | Ink Primary | Ink Muted (`>= 4.5:1` on Glass) | Highlight | Done Badge (`bg / ink`) |
|---|---|---|---|---|---|---|---|---|
| **Blood** *(default)* | Dark | `#0D0D0D → #141012` | `#C01933 → #D92640` / `#FFFFFF` | `#DC1F3A → #FF4258` | `#E6E4E0` | `rgba(230,228,224,0.72)` | `#D8C496` | `#7FA67C / #0D140E` |
| **Gruvbox** | Dark | `#1D2021 → #282828` | `#FE8019 → #FABD2F` / `#1D2021` | `#FE8019 → #FABD2F` | `#EBDBB2` | `rgba(235,219,178,0.76)` | `#C7CA3B` | `#B8BB26 / #1D2021` |
| **Tokyo Night** | Dark | `#16161E → #1A1B26` | `#7AA2F7 → #BB9AF7` / `#16161E` | `#7AA2F7 → #BB9AF7` | `#C0CAF5` | `rgba(192,202,245,0.78)` | `#7DCFFF` | `#9ECE6A / #16161E` |
| **Pink Bliss** *(UwU)* | Light | `#FFE8E6 → #FBEAF4` | `#B81D64 → #CC2B74` / `#FFFFFF` | `#B81D64 → #D92B7A` | `#341A29` | `rgba(52,26,41,0.76)` | `#94114A` | `#246A50 / #FFFFFF` |

Light themes explicitly set `color-scheme: light` and light-tinted borders (`rgba(52,26,41,0.16)`) so native menus and control outlines remain crisp instead of disappearing into white glass.

### Unified Glass & Control Token Matrix (`src/theme/theme.blood` Contract)

Every floating glass surface reads from **one** material tuple (`ui.Glass.Surface` / `ui.Glass.Pill`, `frost: 0.84`, `ui.GlassRim` sheen/rim, `1pt` border). In the HTML preview, the specular top-to-bottom tint uses a CSS `165°` gradient + `blur(26px) saturate(145%)`; in native Blood `pkg/ui`, `ui.Gradient` is strictly 2-stop axis-aligned (`vertical: bool`), while diagonal glass light comes from `ui.GlassRim { width, glow_spread, glow, prism, sheen, corner, wash }`. Contrast is verified `>= 4.5:1` muted / `>= 6.36:1` primary even over pure `#FFFFFF` manga pages (dark themes) and `#000000` covers (`Pink Bliss`).

> **Verified `pkg/ui` Cross-Platform & Overlay Caveats (Phase 0 Source Audit):**
> - **`MAX_FROSTED = 8` hard limit (`pkg/ui/mac/metal_mac.m`):** macOS blurs at most 8 `QUAD_FROST` overlay quads per frame (any beyond draw unfrosted). Our maximum simultaneous count is **5** (mobile Settings + bottom dock + modal + toast) — never add per-tile or per-row frost.
> - **Windows & Linux blur parity:** `win/shell_win.c` leaves `UI_CAP_GLASS` unset and `linux/shaders.wgsl.inc` currently omits backdrop blur — both render tinted rim-lit glass cleanly, so `glass_fill` / `glass_fallback` **must** remain AA-readable without blur.
> - **`blocks_input: false`:** `ui.Style { overlay: true }` defaults to `blocks_input: true`. Always pass **`blocks_input: false`** on non-modal frosted surfaces (sidebar rail, search bar, Settings pill bar, active Settings card, bottom dock, Reader HUD) so clicks and focus pass through normally.

| Token | Blood *(default)* | Gruvbox | Tokyo Night | Pink Bliss *(light)* |
|---|---|---|---|---|
| **`glass_fill`** *(2-stop tint; `165°` in preview)* | `rgba(36,28,31,0.84) → rgba(17,14,16,0.82)` | `rgba(44,40,36,0.86) → rgba(27,29,30,0.84)` | `rgba(30,33,48,0.86) → rgba(20,22,32,0.84)` | `rgba(255,255,255,0.88) → rgba(255,238,246,0.84)` |
| **`glass_fallback`** *(no blur)* | `rgba(20,16,18,0.94)` | `rgba(30,32,31,0.94)` | `rgba(22,24,36,0.94)` | `rgba(255,245,250,0.96)` |
| **`glass_rim`** | `rgba(230,228,224,0.15)` | `rgba(235,219,178,0.16)` | `rgba(192,202,245,0.16)` | `rgba(52,26,41,0.14)` |
| **`glass_spec`** *(inset top)* | `rgba(255,255,255,0.24)` | `rgba(255,244,214,0.24)` | `rgba(224,232,255,0.24)` | `rgba(255,255,255,1.0)` |
| **`surface_active`** | `rgba(220,31,58,0.20)` | `rgba(254,128,25,0.20)` | `rgba(122,162,247,0.20)` | `rgba(184,29,100,0.13)` |
| **`active_rim`** | `rgba(255,92,112,0.34)` | `rgba(250,189,47,0.36)` | `rgba(125,207,255,0.34)` | `rgba(184,29,100,0.28)` |
| **`switch_off_track` / `thumb`** | `rgba(230,228,224,0.26)` / `#FFFFFF` | `rgba(235,219,178,0.28)` / `#1D2021` | `rgba(192,202,245,0.28)` / `#16161E` | `rgba(52,26,41,0.34)` / `#FFFFFF` |
| **`scrub_thumb`** | `#FFFFFF` | `#EBDBB2` | `#C0CAF5` | `#341A29` |
| **`focus` / `halo`** | `#FF4258` / `rgba(255,66,88,0.28)` | `#FABD2F` / `rgba(250,189,47,0.28)` | `#7DCFFF` / `rgba(125,207,255,0.28)` | `#B81D64` / `rgba(184,29,100,0.24)` |
| **`danger`** *(text / border / bg)* | `#FF7B8C` / `0.45` / `0.14` | `#FF7866` / `0.45` / `0.14` | `#FF8AA0` / `0.45` / `0.14` | `#9B1638` / `0.42` / `0.10` |
| **`dot_reading`** | `#FF5C70` | `#FABD2F` | `#7AA2F7` | `#B81D64` |
| **`menu_bg` / `menu_ink`** | `#1A1819` / `#E6E4E0` | `#282828` / `#EBDBB2` | `#1F2335` / `#C0CAF5` | `#FFF7F9` / `#341A29` |

### Custom Theme `.toml` Schema (`~/.config/shiro/themes/*.toml`)

Parsed via `pkg/toml` when Settings opens or **Reload** is clicked. Missing optional keys fall back cleanly to the matching polarity preset (**Blood** for `is_light = false`, **Pink Bliss** for `is_light = true`). Malformed TOML files never crash — emit a non-blocking warning toast/banner naming the filename and keep the previous active theme.

| Key | Type | Required | Default / Fallback | Notes |
|---|---|---|---|---|
| `name` | `str` | Yes | Filename stem | Shown in Settings `Theme` dropdown |
| `is_light` | `bool` | No | `false` | Sets light/dark polarity, rims, and contrast base |
| `bg_top` | hex `str` | Yes | `#0D0D0D` / `#FFE8E6` | Canvas gradient top stop |
| `bg_bottom` | hex `str` | Yes | `#141012` / `#FBEAF4` | Canvas gradient bottom stop |
| `accent_a` | hex `str` | Yes | `#C01933` / `#B81D64` | Text-safe accent gradient start |
| `accent_b` | hex `str` | Yes | `#D92640` / `#CC2B74` | Text-safe accent gradient end |
| `accent_highlight` | hex `str` | No | `#D8C496` / `#94114A` | Active icon/meta highlight |
| `ink_primary` | hex `str` | Yes | `#E6E4E0` / `#341A29` | Primary foreground ink (`ink_secondary` / `ink_muted` derived) |
| `reader_backdrop` | hex `str` | No | `#0A0A0A` / `#FFF4F5` | Pure matte Reader canvas |
| `frost_strength` | `f32` | No | `0.84` | Clamped to `[0.68, 0.96]` to preserve AA text contrast |

### Named Rules
**The Artwork First Rule.** Cover art and manga pages carry zero tint, blur, stickers, or gradient badges at rest. Unread indicators stay whisper-quiet (tiny high-contrast count badge or subtle dot in the outer corner).

**The Floating-Only Glass Rule.** Never stack frosted glass inside frosted glass. Glass belongs strictly on floating navigation, overlays, HUD, modals, and the **4 Settings section sheets** (which stay elevated glossy slabs on desktop/mobile). `Collections & Folders` lists and `Series Detail` volume rows stay flat hairline rules — never nested card soup.

**The Zero Jargon Rule.** No internal package names, database labels, filesystem paths, or architecture notes in primary UI copy. Put technical details inside collapsible Settings guides or secondary Info sheets.

**The Tokenized Theme Rule.** Every color, border, scrim, option background, and focus ring reads from `ThemePalette` (built-in preset or `~/.config/shiro/themes/*.toml`).

## Typography

**Primary UI Family:** Platform system sans with complete CJK fallback: `"Noto Sans JP", "Noto Sans KR", "Noto Sans SC", sans-serif`.
**Monospace Family:** Platform monospace strictly for compact shortcut keycaps (`/` , `Ctrl+K`, `Esc`).

- **Display Title** (`34pt` desktop / `26pt` mobile, Bold `700`, leading `1.08`, tracking `-0.03em`): Series Detail hero title.
- **Page Title** (`24pt`, Bold `700`, leading `1.15`, tracking `-0.025em`): `Continue`, `Library`, `Settings`.
- **Section Title** (`17pt`, Semibold `600`, leading `1.25`): `Volumes`, `Appearance`.
- **Card Title** (`14pt`, Semibold `600`, leading `1.30`): Series & Continue titles (single line truncated cleanly).
- **Body** (`14pt`, Regular `400`, leading `1.45`): Synopses, settings descriptions, empty states.
- **Meta Tabular** (`12pt` **minimum readable floor**, Medium `500`, `tnum`): `21 / 41`, `Ch. 92`, `p. 18 / 224`.
- **Keycap** (`11pt`, Semibold `600`, monospace): Desktop-only shortcut hints (`/`).

### Long-Title, Isekai & CJK Overflow Contract
Manga libraries regularly contain 100+ character light-novel/isekai titles and unspaced CJK strings (`転生したらスライムだった件`). Every surface has one explicit rule so **volume/page numbers never disappear** and **cards never break alignment**:
- **Library cover tiles & Continue cards:** **2-line clamp** (`line-height: 1.3`, `overflow-wrap: anywhere` in preview; Phase 0 verifies `View.text_box` fixed-2-line clip or grapheme-safe truncation in Blood since `pkg/ui` exposes single-line ellipsis natively without a CSS `line-clamp` property), with full title tooltip on desktop hover. Progress/volume row (`Vol. 7 · p. 18 / 248` or `5 / 8`) sits on its own **un-truncated** `white-space: nowrap` line below.
- **Series Detail hero:** Shows the **full unabridged title** using fluid `clamp(22pt, 3.6vw, 34pt)`, `line-height: 1.12`, `text-wrap: balance`, and `overflow-wrap: anywhere`. Synopsis uses `max-width: 62ch` and `text-wrap: pretty`.
- **Volume rows:** **2-line clamp** on chapter/volume subtitle while pinning `Vol. 14` and `%` status permanently.
- **Reader top title pill (Split-Truncation Rule):** Never concatenate title + volume into one string that chops off the volume number. Render **two flex children** inside `.hud-title-pill`:
  1. `series_name` (`min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;`) — truncates cleanly first.
  2. `· Vol. 14` (`flex-shrink: 0; white-space: nowrap;`) — **always 100% visible**, even on a `320pt` phone!
- **Perceptual light-on-dark tuning:** Dark themes lift tracking slightly (`+0.005em` body/clamped titles) and keep `line-height >= 1.3` for CJK stroke clarity.

## Layout — 3-Tier Adaptive Shell

| Tier | Breakpoint | Navigation | Top Bar | Continue Strip | Cover Grid | Series Detail | Reader |
|---|---|---|---|---|---|---|---|
| **Wide Desktop** | `>= 1180pt` | **Floating smoked-glass sheet** (`224pt`, inset `14pt` off top/left/bottom, `22pt` squircle, `[` collapse toggle, icon + label rows) | **Pure full-width glossy search capsule** (`48pt`, whole bar clickable, `/` keycap) — Sort lives in Library header | 3-column horizontal strip (cover + title + 3pt bar + `Ch. 92`) | Fluid `auto-fill minmax(168pt, 1fr)` `2:3` portrait jackets | Side-by-side: `260pt` cover + editorial hero & hairline volume list | Auto-hiding HUD; Double Spread or Single or Webtoon |
| **Compact / Vertical / Tablet** | `640–1179pt` | Same floating glass sheet detaches as an **inset slide-over drawer** (`top/left/bottom: 12pt`, `22pt` squircle) | Circular glossy Menu button + **full-width glossy search capsule** | 2-column strip | Fluid `auto-fill minmax(148pt, 1fr)` `2:3` portrait jackets | Compact hero + hairline volume list | Single page default in portrait; spread in landscape |
| **Phone / Narrow Vertical** | `< 640pt` | Same floating glass sheet rotates into a **glossy Bottom Dock Bar** (`left/right/bottom: 12pt`, `999pt` capsule; 4 primary destinations: **`Library · Continue · Collections · Settings`**, `>= 50pt` targets + safe-area inset) | Circular glossy Menu button + **full-width glossy search capsule** on browse views (hidden on Detail/Settings) | Clean 1-column vertical stack (zero hidden-scrollbar clipping; all items reachable on mouse & touch) | Fluid `auto-fill minmax(min(124pt, 100%), 1fr)` (2–3 crisp `2:3` cols) | Horizontal compact hero (`108pt` cover beside title); when stacked `< 380pt`, **centered** via `ui.Box { align: .Center }` + `ui.TextAlign.Center`; **volume list stays left-aligned** for scanability | **Forced single-page (`1fr`)**; `inset: 0`; thumb-zone bottom scrubber (`44pt` hit area) |

- **Aspect Ratio Lock:** Every manga cover uses `aspect-ratio: 2 / 3` (`width: 100%; height: auto;`) — never fixed pixel heights that distort into skinny strips or bricks.
- **Overflow Hygiene:** Use `overflow-x: clip` (never `hidden` masking clipped buttons). Wrap flex headers & settings rows cleanly below `640pt`.

## Elevation & Depth

| Layer | Blood `pkg/ui` Surface | Treatment | Usage |
|---|---|---|---|
| **Layer 0 — Canvas** | `ui.Gradient` (`vertical: true`) | Quiet ambient drift (`alpha: 0.10–0.14`) | Root theme backdrop or extracted Series Detail backdrop |
| **Layer 1 — Content** | Borderless canvas / `1pt` hairline rules | Subtle lift shadow only on covers (`shadow_blur: 18, dy: 8, alpha: 0.34`) | Cover jackets, Continue rows, hairline volume lists, Collections & Folders |
| **Layer 2 — Floating Glass Bars & Pills** | `ui.Glass.Pill` + `overlay: true, frost: 0.84` | **One unified smoked-glass material** (`blur 26pt · sat 145%`, identical diagonal sheen `--glass-fill`, `1pt` `--glass-rim`, `1pt` top `--glass-spec`, `--shadow-float`) — WCAG AA verified even over `#FFFFFF` pages & `#000000` covers | Search capsule, circle buttons, persistent full-width Settings pill bar, Mobile Bottom Dock, Reader auto-hide HUD capsules, Toasts |
| **Layer 3 — Floating Glass Sheets & Modals** | `ui.Glass.Surface` + `overlay: true, frost: 0.84` | **Exact same unified material** (`--glass-fill`, `--glass-blur`, `--glass-rim`, `--glass-spec`) with deeper sheet shadow (`--shadow-slab`) | Sidebar rail, slide-over Drawer, active Settings section card, Quick Switcher (`Ctrl+K`), Shortcut Cheat Sheet (`?`), Confirmation dialog |

## Shapes

- **Concentric Corner Rule:** Whenever a nested element sits inside a padded container, `outer_radius = inner_radius + padding` — zero bulgy corners.
- **Covers (`10pt` squircle):** Crisp book-jacket corners using `ui.CornerShape.Squircle`.
- **Continue Strip & Drawers (`14pt` squircle):** Quiet restrained rounding.
- **Modals (`18pt` squircle):** Elevated Quick Switcher and dialogs.
- **Capsules (`999pt`):** Reserved strictly for the **primary CTA**, **active filter/mode toggle**, **floating Reader HUD**, and **tiny unread counters**.

## Components

Built strictly from official `pkg/ui` / `ui.kit` primitives styled through `ThemePalette`:

1. **Navigation Item (Rail / Drawer / Bottom Bar):** Borderless ghost state at rest; soft translucent tint when active; clear semantic icon + text label (never icon-only mystery buttons). `>= 44pt` touch height on `< 640pt`.
2. **Search Bar + Command Trigger:** Clean `<input type="search">` (`/` shortcut) paired with quiet Sort dropdown and `Ctrl+K` Quick Switcher trigger. Zero wrong-scope reader toggles in Library.
3. **Continue Item (3 signals max):** Crisp `2:3` thumb + Series title + thin `3pt` accent progress line with `Ch. 92` tabular label. Clicks resume straight into Reader.
4. **Cover Tile (3 signals max):** Pure borderless `2:3` squircle cover (tiny quiet unread dot/count only when `> 0`) + Series title + `21 / 41`. Clicks open Series Detail.
5. **Series Detail Hero:** Pure untouched `2:3` jacket + Display Title + quiet meta line (`Author · Year · 41 Volumes`) + **1 primary `Continue` CTA** + **1 overflow `⋯` menu** (Mark Read, Folder Info, isolated Remove).
6. **Hairline Volume Row:** Airy row separated only by `1pt` hairline rules (no nested boxes!). Adapts cleanly to 2-line stacked layout on `< 640pt`.
7. **Reader HUD (Split Floating Unified Glass, Icon-Led, Auto-Hiding):** Top bar splits cleanly into three balanced `.glass-pill` capsules using the **exact same unified smoked-glass material** as the sidebar, search bar, Settings pill bar, and mobile bottom dock (verified `>= 4.5:1` muted / `>= 6.36:1` primary contrast even over pure `#FFFFFF` manga pages): circular **Back chevron** (left), quiet **Series/Volume title** (center), and icon-only **Reading Direction + Spread/Single toggle** (right). Bottom bar is one sleek `.glass-pill` scrubber with **Prev/Next chevrons**, themed gradient progress track, and single `18–19 / 224` counter (tail page shown solo). **RTL mirroring:** when reading RTL, scrubber fills right-to-left (`‹` = Next, `›` = Prev). **Canonical `640pt` seam:** phones (`width < 640pt`) force Single Page and **hide the Spread toggle entirely**; tablets (`width >= 640pt`, including portrait tablets) and desktops keep the Spread toggle available (defaulting to Single `< 900pt` and Spread `>= 900pt`).
8. **Settings Sheet & Persistent Glass Pill Bar:** No `All` tab — strictly separated tabs (**`Appearance · Reader · Library · Shortcuts`**, defaulting to `Appearance`) live inside a **persistent, full-width floating `.glass-pill` tab bar** modeled identically on the Mobile Bottom Dock (equal-column distribution so future tabs split width uniformly, `56pt` horizontal icon+label `>= 640pt` / `62pt` stacked icon+label `< 640pt`, matching active pill fill + `--active-rim` + top `--spec`, sticky across the view without overlapping the tablet menu button). Directly beneath, the single active `.glass-slab` section card spans the **exact same `100%` width** with balanced internal spacing and `>= 44pt` touch targets.
9. **Empty & Error States:** Centered calm empty state (`Add Manga Folder` CTA) + non-blocking inline warning banners for unreadable archives or malformed `.toml` files.

## Motion (`ui.motion` & `pkg/motion`)

**Zero custom animation math.** Every animation in `shiro` runs exclusively on Blood's official closed-form analytical spring engine (`pkg/ui/motion/spring.blood`, `pkg/motion`, `ui.Style`, `View.shared`, `View.spring_size`, and `ui.kit`). Because `ui.motion.pose(seg, t)` is a pure function of host monotonic presentation time `t_ns` (not fixed-timestep accumulation or per-frame substeps), every spring follows the **exact same physical trajectory at 60 Hz, 120 Hz, 144 Hz, 240 Hz, 360 Hz, or variable refresh (VRR)** — late frames land at the exact real-time pose, and mid-flight interruptions keep position and velocity continuous via `retarget_at`.

### Motion Thesis
- **Focal moment — Lifting a book jacket (iOS Books / App Store feel):** Opening a series from **Library** or **Continue** hands the exact `2:3` cover rect (with velocity preserved) into **Series Detail** via `View.shared("series-cover-${id}")` on **`ui.motion.MORPH`** (`0.30s / 0.27s, bounce: 0.16 / 0.08` — subtle, poised tactile settle), while the extracted cover-art backdrop and volume list settle cleanly underneath (`fade_enter: true`, `ui.motion.SETTLE`).
- **Continuity:** Navigation active plates (Settings pill bar, Mobile Bottom Dock) use Blood's official single shared selection-plate pattern (`ui.kit.segments`) with **`ui.motion.LEAD` (`0.15s`) + `ui.motion.TRAIL` (`0.22s`)** so the leading edge shoots ahead and the trailing edge smoothly catches up like iOS segmented controls. Desktop rail collapse (`[`) uses `View.spring_size()` (`ui.motion.REFLOW`). Tablet slide-over drawer glides with `ui.motion.GLIDE` + fading `SWIFT` scrim. View switches (`Library ↔ Continue ↔ Browse ↔ Detail ↔ Settings ↔ Empty`) and Reader open/close use `fade_enter` + subtle `enter_dy` (`ui.motion.GLIDE`).
- **Feedback:** Tactile iOS-inspired response strictly from Blood's official tokens — capsule-thumb press stretch (`ui.kit.SwitchSize.thumb(pos, stretch)` on `ui.motion.SNAP.enter`), **`ui.engine.rubber`** Apple-exact rubber-band overscroll (`RUBBER = 0.55`) on every scroll container, **`ui.motion.MORPH`** scale/rise on modals (`Ctrl+K`, `?`, Confirm) and popovers, **`ui.motion.POP`** (`0.25s, bounce: 0.15`) on primary CTA / toast / expand rail button, and **`ui.motion.SWIFT`** (`0.20s / 0.15s`) fade+offset on Reader auto-hide HUD pills.
- **Budget:** `frost` blur strength is **never** animated frame-by-frame. Idle tiles in 1,000+ series libraries never opt into `animate: true` (keeping live track count tiny; Blood's `Tracks` auto-sweeps settled entries back to zero). Only filter/sort arrivals stagger cleanly (capped `<= 168ms`).

### Official Blood Token Mapping

| Surface / Interaction | Official Blood API | Official Token (`enter / exit`) | Duration / Bounce | `MotionPref.Reduced` |
|---|---|---|---|---|
| **Library → Detail Cover** *(Focal)* | `View.shared("series-cover-${id}")` | `ui.motion.MORPH` | `0.30s / 0.27s`, `0.16 / 0.08` | Snaps rect; keeps Fade |
| **View & Tab Transitions** | `ui.Style { fade_enter, enter_dy: 8–10.0 }` | `ui.motion.GLIDE` | `0.28s / 0.23s`, `0.0` | Keeps fade; snaps offset |
| **Series Detail Adaptive Backdrop** | `ui.Style { fade_enter, fade_exit, transition }` | `ui.motion.SETTLE` | `0.30s / 0.24s`, `0.0` | **Preserves smooth fade** |
| **Sliding Active Pill (Settings / Dock)** | Shared plate (`ui.kit.segments` pattern) | `ui.motion.LEAD` + `ui.motion.TRAIL` | `0.15s` lead / `0.22s` trail, `0.0` | Snaps plate; keeps ink fade |
| **Sidebar Rail Collapse (`[`)** | `View.spring_size()` | `ui.motion.REFLOW` *(default)* | `0.40s / 0.32s`, `0.0` | Snaps width instantly |
| **Tablet Slide-Over Drawer** | `ui.Style { animate, fade_enter, fade_exit }` | `ui.motion.GLIDE` (sheet) / `SWIFT` (scrim) | `0.28s / 0.23s`, `0.0` | Snaps slide; keeps scrim fade |
| **Modals (`Ctrl+K`, `?`, Confirm) & Popover** | `ui.kit.dialog` / `popover` + `fade_enter`, `enter_dy: 10.0` | `ui.motion.MORPH` (in) / `SWIFT` (out) | `0.30s` / `0.15s`, `0.16 / 0.0` | Keeps fade; snaps scale/offset |
| **Reader Entrance / HUD Auto-Hide** | `ui.Style { fade_enter, fade_exit, enter_dy: ±8.0 }` | `ui.motion.GLIDE` (view) / `SWIFT` (HUD) | `0.28s` / `0.20s–0.15s`, `0.0` | **Preserves smooth fade** |
| **Reader Page Turn & Spread Toggle** | Directional slide (`GLIDE`) / `Transition.Snap` (opt-out) | `ui.motion.GLIDE` / `MORPH` (spread swap) | `0.28s`, `0.0` / `0.30s`, `0.16` | Instant |
| **Overscroll Bounce (Lists/Grid/Detail)** | `ui.engine.rubber` / `band` / `unband` | Built-in Apple formula (`RUBBER = 0.55`) | Native continuous | Snaps past bounds |
| **Switches** | `ui.kit.switch` + `SwitchSize.thumb(pos, stretch)` | `ui.motion.SNAP` *(built-in)* | `0.25s`, `0.0` + press stretch | Snaps |
| **Primary CTA / Toasts / Expand Rail** | `ui.kit.toast_stack` + `fade_enter` / `enter_dy: 10.0` | `ui.motion.POP` (in) / `SWIFT` (out) | `0.25s` / `0.15s`, `0.15 / 0.0` | Keeps fade; snaps bounce |
| **Accordion (`Custom theme guide`)** | `ui.kit.accordion` + `View.spring_size()` | `ui.motion.SETTLE` | `0.30s / 0.24s`, `0.0` | Snaps open/close |
| **Hover / Press / Scrubber Feedback** | `ui.Style { hover_bg, pressed_bg, hover_opacity }` | `ui.motion.INSTANT` | `0.10s / 0.10s`, `0.0` | Minimal fade |
| **Page Counter *(optional)*** | `ui.kit.Odometer.with_spring` | `ui.motion.SWIFT` | `0.20s`, `0.0` | Static tabular readout |
| **Explicitly Static** | Idle 1,000+ cover grid, `frost` blur strength, window-resize text | `Transition.Snap` | `0ms` | N/A |

### Motion Rules & `MotionPref` Wiring
- **Settings → Appearance → Motion** (`System / Full / Reduced / Instant`) maps directly to **`ui.Session.set_motion(mut s, pref)`** (`ui.MotionPref.Full`, `.Reduced`, `.Instant`).
- `MotionPref.Reduced` is handled centrally by `ui.motion.Curve.resolve`: **keeps `Fade`, `Scroll`, and `Reveal` smoothly animated** while snapping `Geometry` (`X`/`Y`/`Width`/`Height`/`Radius`/`Border`/`Shared`).
- **Rule:** Never combine `View.spring` with `Style.animate` or `Style.transition` on the same node (Blood explicitly warns it double-slides on mid-flight updates). Use `ui.Style { fade_enter, fade_exit }` — not `View.spring` — for opacity fades so `.Reduced` preserves smooth fades.
- **Rule:** Zero custom `ui.motion.Spring { duration, bounce }` magic numbers — stick strictly to Blood's named `ui.motion.*` tokens.

## Adding a New Feature Checklist (For Future Agents & PRs)

> **Important `ui.kit` Theming Note:** `ui.tokens.Theme` is strictly `enum Theme { Dark, Light }`. To render custom palettes (**Blood / Gruvbox / Tokyo Night / Pink Bliss + `.toml`**), reuse `ui.kit`'s **headless state machines** (`AccordionState`, `PopoverState`, `ToastQueue`, `SwitchPose`, `SwitchTrack`, `Odometer`, `ui.engine.rubber`) paired with `ThemePalette`-styled `ui.View` / `ui.Style` primitives (or `ThemeScopeStack.push_theme` / `ui.Theme`), passing `ui.tokens.Theme.Dark/.Light` to `Window.set_theme` and any stock kit surface.

Before shipping any new view, sheet, setting, or control in `shiro`, match these exact conventions:

| UI Need | Official `pkg/ui` / `ui.kit` Widget | Surface Treatment | Motion Token |
|---|---|---|---|
| New top-level destination | Nav row in Rail & Drawer; mobile dock stays capped at **4** items (`Browse` holds overflow) | Ghost at rest; shared active pill plate | `ui.motion.LEAD` + `TRAIL` (plate), `GLIDE` (view) |
| New Settings section | Add one equal-width tab to persistent `.glass-pill` tab bar + one `.glass-slab` panel | Unified `.glass-slab` card, `1pt` hairline rows | `LEAD`/`TRAIL` (plate), `GLIDE` (panel) |
| Collection / file / volume list | Flat list rows separated by `1pt` hairline rules | **Never** glass cards (no nested glass!) | `ui.engine.rubber` overscroll; idle rows static |
| Toggle / enum option | `ui.kit.switch` (`SwitchSize.thumb` stretch) / `ui.kit.select` | Tokenized border & `menu_bg`/`menu_ink` | `ui.motion.SNAP` (built into switch) |
| Collapsible guide / section | `ui.kit.accordion` + `View.spring_size()` | Hairline divider inside host card | `ui.motion.SETTLE` |
| Confirmation / modal dialog | `ui.kit.dialog` (required for destructive actions) | Unified `.glass-slab` + `SWIFT` scrim | `ui.motion.MORPH` (in) / `SWIFT` (out) |
| Contextual menu / popover | `ui.kit.menu` / `ui.kit.popover` | Unified `.glass-slab` | `ui.motion.MORPH` (in) / `SWIFT` (out) |
| Slide-over edge sheet | `ui.kit.drawer` | Unified `.glass-slab` + `SWIFT` scrim | `ui.motion.GLIDE` |
| Status notification / error | `ui.kit.toast_stack` (`FeedbackTone`) | Unified `.glass-pill` | `ui.motion.POP` (in) / `SWIFT` (out) |
| Cover-to-detail navigation | `View.shared("series-cover-${id}")` | Borderless `2:3` squircle cover | `ui.motion.MORPH` |
| Rolling digit counter | `ui.kit.Odometer.with_spring` | Tabular numerals (`tnum`) | `ui.motion.SWIFT` |

- **Tokens only:** In Blood code, read every color, radius, spacing, glass stop, and spring from `src/theme/theme.blood` (`ThemePalette`) and `ui.motion.*`. Zero hardcoded hex colors or magic durations.
- **Responsive check:** Test `>= 1180pt` (rail), `640–1179pt` (drawer), `< 640pt` (bottom dock, forced single-page Reader, hidden Spread toggle), and `320pt` ultra-thin width. Touch targets `>= 44×44pt`.
- **Edge cases:** 80+ char isekai titles, unspaced CJK titles, split-truncation Reader pill (`· Vol. X` never clips), RTL scrubber mirroring, empty/loading/error states, and zero developer jargon.
- **Accessibility:** Full keyboard reachability, visible `:focus-visible` ring, `aria-current` / `role="tablist"` / `aria-hidden` parity, `MotionPref.Reduced` + `.Instant` support, and WCAG AA `>= 4.5:1` across all 4 presets including **Pink Bliss** light mode.

## Do's and Don'ts

### Do:
- **Do** float `2:3` squircle manga covers borderless on the canvas — let the artwork breathe.
- **Do** reserve frosted Liquid Glass strictly for floating bars, bottom nav, drawer, Reader HUD, and modals.
- **Do** enforce WCAG AA (`>= 4.5:1`) contrast across every theme preset and adaptive cover backdrop.
- **Do** support all 3 adaptive tiers (`>= 1180`, `640–1179`, `< 640`) with real navigation and single-page Reader on narrow/portrait screens.
- **Do** use real semantic, focusable controls (`>= 44×44pt` on touch), visible `:focus-visible` rings, and honor `.Reduced`/`.Instant` motion.

### Don't:
- **Don't** wrap every cover card or volume row inside glowing bordered glass boxes.
- **Don't** stamp `ADAPTIVE GRADIENT`, `READING`, or bright gradient stickers onto cover jackets.
- **Don't** leak internal package names (`pkg/kmeans`, `SQLite`), raw paths, or spec notes into UI copy.
- **Don't** hide navigation below `820px` without providing a drawer or thumb-zone bottom bar.
- **Don't** force a 2-page spread on narrow/portrait screens.
- **Don't** build in-app color pickers — custom themes live cleanly in `~/.config/shiro/themes/*.toml`.
