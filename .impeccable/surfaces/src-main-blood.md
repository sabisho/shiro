---
version: 1
slug: "src-main-blood"
primary_target: "src/main.blood"
related_targets: []
---

# Surface Brief: Main Desktop App Shell & Library

- **Scope:** Full cross-platform native desktop manga reader built on BloodLang `pkg/ui` (`Library Home`, `Series Detail`, `Reader`, `Quick Switcher`, `Settings & Theme Studio`).
- **Mode:** Operate (Library, Detail, Quick Switcher, Settings) + Experience (Distraction-free Reader canvas).
- **Audience & Job:** Local manga collectors managing 1,000+ series and 10,000+ chapters offline from CBZ/ZIP archives and image folders, reading in extended sessions with vim-first keyboard control.
- **Proof & Constraints:** Offline-first zero-network, SQLite via `pkg/bsqlite`, CJK/Unicode titles & filenames, HiDPI scaling, reduced-motion support, and official Blood `pkg/ui` GPU rendering on Linux, macOS, and Windows.
- **App Name:** `shiro` (repository folder: `bloody-read`).
- **Open Decisions:** Optional filesystem auto-watch (`pkg/watch`) in v1 vs manual rescan.

## Direction contract

- **THESIS:** Smoked optical glass chrome rendered 100% by BloodLang's official `pkg/ui` GPU shaders (Liquid Glass rims, frosted backdrop overlays, dithered two-stop gradients, squircles, and capsules) recedes behind full-color manga covers and zero-stutter ink pages, refusing the flat opaque slate boxes of typical manga readers.
- **OWN-WORLD:** Blood default palette (`#0D0D0D` → `#151012`, smoked warm-bone glass, crimson→coral `#DC1F3A` → `#FF4258` `ui.Gradient`, bone ink `#E3E1DD`, parchment highlight `#D1BC8C`), unified top-left `ui.GlassRim` catch-lights, 4 built-in presets (`Blood`, `Gruvbox`, `Tokyo Night`, `Pink Bliss`) + `~/.config/shiro/themes/*.toml` via `ui.kit.select`, and cover-art extracted dominant gradients (`pkg/kmeans` + `pkg/color`) on Series Detail.
- **STORY:** Open to the Continue Reading strip and full library grid; search instantly with `/` or `Ctrl+K`; navigate effortlessly with `h/j/k/l`; enter a distraction-free RTL/LTR/spread/webtoon reader with auto-hiding frosted HUD; customize themes live in Settings with zero restarts.
- **FIRST VIEWPORT:** Two-region glass shell (`18pt` outer gap): `248pt` `ui.Glass.Surface` collection rail on the left; right column led by a `60pt` floating frosted capsule toolbar (`search /`, sort/mode `ui.Glass.Pill` toggles, density readout), 3-column Continue Reading glass card strip with gradient progress bars and edge-locked RTL/LTR badges, and a 6-column portrait squircle cover grid below.
- **FORM:** Obsidian Prism (candidate 4, assigned index 4, re-roll round 1; `seed:b6c80b387affd8db`).
- **FINISH:** "unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance"
