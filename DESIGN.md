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

# Design System: shiro

<!-- impeccable:design-map -->
Name: shiro
Colors: primary: accent-primary #C01933; secondary: accent-secondary #D92640; tertiary: accent-highlight #D8C496; surface: chrome-glass rgba(36, 28, 31, 0.84); neutral: blood-void #0D0D0D (+11 more in the sidecar)
Fonts: System UI Sans (display-title, page-title, section-title, card-title, body, meta-tabular); System UI Mono (keycap)
Type sizes: display-title 34pt, page-title 24pt, section-title 17pt, card-title 14pt, body 14pt, meta-tabular 12pt, keycap 11pt
Spacing: page-pad 24pt, page-pad-mobile 16pt, grid-gap 20pt, grid-gap-mobile 14pt, rail-w 220pt, topbar-h 56pt, bottom-nav-h 64pt
Radius: cover 10pt, card 14pt, sheet 20pt, slab 22pt, modal 18pt, pill 999pt, brand-mark 8pt, keycap 6pt
North Star: "Quiet Gallery, Floating Glass"
Rules:
- The Artwork First Rule. Cover art and manga pages carry zero tint, blur, stickers, or gradient badges at rest.
- The Floating-Only Glass Rule. Never stack frosted glass inside frosted glass.
- The Zero Jargon Rule. No internal package names, database labels, filesystem paths, or architecture notes in primary UI copy.
- The Tokenized Theme Rule. Every color, border, scrim, option background, and focus ring reads from `ThemePalette` (built-in preset or `~/.config/shiro/themes/*.toml`).
Don't:
- Don't wrap every cover card or volume row inside glowing bordered glass boxes.
- Don't stamp `ADAPTIVE GRADIENT`, `READING`, or bright gradient stickers onto cover jackets.
- Don't leak internal package names (`pkg/kmeans`, `SQLite`), raw paths, or spec notes into UI copy.
- Don't hide navigation below `820px` without providing a drawer or thumb-zone bottom bar.
- Don't force a 2-page spread on narrow/portrait screens.
- Don't build in-app color pickers — custom themes live cleanly in `~/.config/shiro/themes/*.toml`.
Do:
- Do float `2:3` squircle manga covers borderless on the canvas — let the artwork breathe.
- Do reserve frosted Liquid Glass strictly for floating bars, bottom nav, drawer, Reader HUD, and modals.
- Do enforce WCAG AA (`>= 4.5:1`) contrast across every theme preset and adaptive cover backdrop.
- Do support all 3 adaptive tiers (`>= 1180`, `640–1179`, `< 640`) with real navigation and single-page Reader on narrow/portrait screens.
- Do use real semantic, focusable controls (`>= 44×44pt` on touch), visible `:focus-visible` rings, and honor `.Reduced`/`.Instant` motion.
Map: pkg/color
Map: pkg/ui
Map: pkg/motion
Full: .impeccable/design-full.md (read a section when you need its detail)
