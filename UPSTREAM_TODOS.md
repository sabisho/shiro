# Upstream `pkg/ui` Tracking TODOs

This file tracks temporary workarounds where Blood `0.0.30`'s vendored `pkg/ui` does not yet ship an official cross-platform API. When upstream Blood adds each official capability, delete the temporary code and migrate cleanly.

---

## UT-1: Native Linux / Mobile File & Folder Picker (`ui.desktop.open_files`) — `anomalyco/blood#171`

- **Why it exists today:**
  - `pkg/ui/desktop/mac/desktop_mac.m` implements real native `NSOpenPanel` (Finder) on macOS.
  - `pkg/ui/desktop/win/desktop_win.c` implements real native `IFileOpenDialog` (Explorer) on Windows (single-type only: cannot mix files + dirs in one dialog).
  - `pkg/ui/desktop/desktop_stub.c` unconditionally returns `BLOOD_DESKTOP_ERR_UNSUPPORTED` on Linux (no XDG `org.freedesktop.portal.FileChooser` backend in Blood `0.0.30`).
  - `pkg/ui/desktop/system.blood` only targets `macos`, `linux`, and `windows` (no Android `ACTION_OPEN_DOCUMENT_TREE` or iOS `UIDocumentPickerViewController` yet).
- **Temporary code to remove when upstream ships:**
  - `src/host/platform/linux_portal.blood`
  - `src/host/platform/linux_portal_tests.blood`
  - Linux-only fallback arm when `ui.desktop.open_files` returns `Error.Unsupported`.
- **Replacement trigger:**
  - Upstream `anomalyco/blood#171` replaces `desktop_stub.c` with a native Linux `org.freedesktop.portal.FileChooser` implementation (and adds Android/iOS targets).
- **Policy:**
  - Never fall back to an in-app file browser (`folder_picker.blood` is removed). If no native picker portal is available on Linux, show a clear non-blocking toast error.
- **How to migrate:**
  1. Bump Blood / `pkg/ui` in `flake.nix` and `pkg/ui/`.
  2. Delete `src/host/platform/linux_portal.blood` and `src/host/platform/linux_portal_tests.blood`.
  3. Call `ui.desktop.open_files(...)` directly for all platforms and remove the Linux portal worker job.
  4. Re-verify adding files and folders on Linux (portal), macOS (Finder), Windows (Explorer), Android, and iOS.

---

## UT-2: Official Cross-Platform Momentum / Inertial Scrolling (`pkg/ui`)

- **Why it exists today:**
  - Blood `0.0.30`'s `pkg/ui` has **no** app-side touchpad coast/momentum engine. `pkg/ui/routing/ephemera.blood` still snaps `scroll_by` and leaves touchpad momentum to the OS.
  - **What shipped in `v0.0.26`–`v0.0.30`:**
    - `v0.0.26`: OS-driven fling momentum binding, stop-tap absorption, `Scene.absorb_fling`, `fit_scrolls`, touch-scroll hover suppression, and overscroll `Stretch` physics/tests.
    - `v0.0.28`: **Smooth discrete mouse-wheel scrolling** (`motion.WheelEase`, `motion.WheelCurve`, `motion.WheelDeltaKind`, `ui.Input.Wheel.{notch, page}`, `#12326`) — resolving discrete wheel glide (`#4821`)! Also shipped **iOS scroll momentum** (`#12269`).
    - On Linux Wayland, `pkg/ui/linux/wayland_linux.c:898-922` now implements `ptr_discrete` / `axis_source` and emits `UI_WHEEL_PRECISE` or `UI_WHEEL_NOTCH` on `EV_SCROLL`, **but still** omits `phase` / `momentum_phase` bits and keeps `ptr_stop` as an empty no-op — so Wayland touchpad scrolling still neither coasts nor triggers `overscroll: .Stretch`.
  - Still open on upstream: Linux Wayland touchpad momentum (`#4204`), Android momentum (`#1633`), and app-driven `v.scroll` (`#5881` / `#1390`).
- **Current official API used in `shiro`:**
  - `ui.Style { overscroll: .Stretch }` across scroll views (`src/screens/library.blood`, `src/screens/continue.blood`, `src/screens/collections.blood`, `src/screens/detail.blood`, `src/screens/reader.blood`, `src/screens/settings.blood`, `src/shell/frame.blood`).
- **Replacement trigger:**
  - Upstream `pkg/ui` ships an official momentum/inertial scrolling API and updates `pkg/ui/linux/wayland_linux.c` (and X11 if needed) to emit `phase`, `momentum_phase`, and `precise` scroll lifecycle bits.
- **How to migrate:**
  1. Bump Blood / `pkg/ui` in `flake.nix` and `pkg/ui/`.
  2. Update `overscroll: .Stretch` / scroll view configuration across `src/screens/*.blood` and `src/shell/*.blood` to enable the new official momentum scrolling API.
  3. Verify smooth inertial scrolling and rubber-band rebound on Linux (Wayland/X11), macOS, Windows, Android, and iOS.

---

## UT-3: Intra-Window Backdrop Blur in Linux WGSL (`pkg/ui/linux/shaders.wgsl.inc`)

- **Why it exists today:**
  - `pkg/ui/linux/shaders.wgsl.inc` (lines `269–358`) implements:
    - `kind == 0`: plain rect with Wallace analytical Gaussian box shadow
    - `kind == 1`: vibrancy hole punch (`vibrancy_fs`, clears alpha for OS window translucency)
    - `kind == 2` / `kind == 3`: `Glass.Surface` / `Glass.Pill` optical rim, Fresnel glow, top-down wash, and specular catch-light
    - `kind == 4`: radial Gaussian glow
    - `kind == 5`: rounded 2-stop linear gradient
  - Unlike macOS Metal (`QUAD_FROST` multi-pass blur, promoted to active capability `UI_CAP_QUAD_FROST` bit 18 in `v0.0.26`), Linux WGSL has **no** intra-window backdrop-blur pass over previously rendered app quads. (`v0.0.26` updated `shaders.wgsl.inc` with `frag_pt` / `sharp_fill_cov` precision fixes only.)
- **Current mitigation in `shiro`:**
  - Enhanced `ThemePalette.glass_rim_spec()` (`glow`, `sheen`, `corner`, `wash`), crisp `1pt` rims, and deeper Tablet slide-over drawer scrim (`0.58` dark / `0.36` light) for clean floating separation without blur.
- **Replacement trigger:**
  - Upstream `pkg/ui/linux` adds a real `QUAD_FROST` / Kawase or Gaussian backdrop-blur render pass in `wgpu_linux.c` + `shaders.wgsl.inc`.

---

## UT-4: Random-Access / Streaming Archive Reader in `pkg/zip`

- **Why it exists today:**
  - Blood `0.0.30`'s `zip.Archive` still only exposes `from_bytes` / `from_bytes_with`, requiring the entire CBZ archive to be read into RAM via `std.sys.Fs.read` just to list pages, read `ComicInfo.xml`, or extract a single cover. (`v0.0.26` added trailing zero-padding support; `v0.0.29` added `Options.validate_paths: bool = true` and `Feature.Symlink` — not streaming I/O.)
  - Inside `Archive.from_bytes_with` (`pkg/zip/zip.blood:258`), every entry's compressed payload is additionally copied via `zip_copy(data[start..entry_end])` into a separate `Vec<u8>`. Opening an archive therefore temporarily holds **~2× the archive size** in heap RAM during parse (e.g., ~1.66 GiB peak for an 832 MiB omnibus volume), and `Archive` holds ~1× the archive size for as long as it stays open.
  - `pkg/zip`'s defaults (`256 MiB` archive, `128 MiB` total uncompressed) are sized for Office documents rather than omnibus CBZ/manga volumes; `shiro` raises `CBZ_MAX_ARCHIVE_BYTES` and `CBZ_MAX_INFLATED_BYTES` to `2 GiB` (`2_147_483_648`) while keeping per-entry caps tight (`32 MiB`). Archives above `2 GiB` (or ZIP64 volumes) cannot be safely read in RAM until upstream ships streaming I/O.
- **Current mitigation in `shiro`:**
  - Single shared `ArchiveSlot` mutex across scanning, thumbnail extraction, and reading guarantees **at most one** CBZ archive is open in memory process-wide (previous archive is freed before loading the next; non-reader archives drop immediately after extracting metadata/entry bytes; leaving Reader sends `PageJob.CloseChapter`).
  - Scanning extracts and caches the cover thumbnail `.webp` while each CBZ is already open so thumbnail workers hit disk instead of re-reading huge archives a second time.
  - Failures surface `basename: <real zip.Error reason>` instead of collapsing all errors into a generic corrupt-archive notice.
- **Replacement trigger:**
  - Upstream `pkg/zip` adds a file-backed / `pread` streaming central-directory reader (or slice-borrowing archive view without `zip_copy`) so scanning, cover extraction, and opening large CBZs never load or duplicate the full archive in memory.

---

## UT-5: OS File & Folder Drag-and-Drop (`CAP_FILE_DROP`) — `anomalyco/blood#166`

- **Why it exists today:**
  - `pkg/ui/window/caps.blood:24` reserves `CAP_FILE_DROP` (bit 17) as `CapState.Reserved` — no host backend implements file-drop event delivery yet.
  - On Wayland, `pkg/ui/linux/wayland_linux.c:415-425` still passes `NULL` to `wl_data_offer_accept`, and `wl_clip_dd_motion` / `wl_clip_dd_drop` remain empty no-ops.
  - `pkg/ui/ui_host_abi.h` defines no `UI_EV_DROP` event kind.
- **Current status in `shiro`:**
  - Waiting on upstream `anomalyco/blood#166`. No implementation or vendored patch.
- **Replacement trigger:**
  - Upstream `anomalyco/blood#166` promotes `CAP_FILE_DROP` to `Active` and ships Wayland/X11/macOS/Windows drop events.
- **How to migrate:**
  1. Bump Blood / `pkg/ui`.
  2. Wire the official file-drop event into `AppMsg` to ingest dropped CBZ/ZIP files and folders cleanly.

---

## UT-6: Multi-Palette Theming for `ui.kit`, Vector Icons on Linux, Element-Anchored Popovers, & Text Ellipsis

- **`ui.kit` theming:** Every `ui.kit.*` renderer accepts only binary `ui.tokens.Theme` (`.Dark | .Light`) and hardcodes `ui.Theme.dark()`/`light()` (`pkg/ui/kit/surface.blood:4-28`). `shiro` uses `ui.kit` headless FSMs/geometry paired with `ThemePalette` components until `ui.kit` accepts custom `ui.Theme` tokens.
- **Linux vector icons:** `pkg/ui/ui_icons.h` maps `v.system_symbol` names to crude Unicode glyphs on Linux (`folder` → `□`, `magnifyingglass` → `?`, `clock` → `o`, `slider.horizontal.3` → `≡`). `shiro` keeps `src/ui/icons/icons.blood` until `pkg/ui` ships a Linux vector icon set.
- **Element-anchored popovers:** `ui.kit.popover` / `menu_with` only align to viewport edges (`Top/Bottom/Left/Right` + `Start/Center/End`), not a trigger node's measured rect.
- **2-line ellipsis:** `View.text_box` clips by box height without ellipsis.

---

## UT-7: `ui.app.Runner` Restrictions for Imperative Host/Scene Integration (`pkg/ui/app`)

- **Why `run_shiro` keeps `ui.engine.RunDriver`:**
  - `ui.app.Runner.next` (`pkg/ui/app/runner.blood:2608`) requires `S: std.Storable`, `Msg: std.Clone + std.Storable`, and `update: |mut S, move Msg, mut ui.Cmds<Msg>| -> () from {}`.
  - `shiro` needs measured node rects (`scene.rect_of`) to anchor Library/Detail/Settings popovers beneath triggers, scroll offsets (`scene.scroll_of`) for Webtoon and Library pagination, direct `sh.upload_image` / `sh.release_image` GPU texture pool management, linear `LibraryDb` / `WorkerPool` handles, and `std.sys.Fs` / `Clock` / `Process` effects.
- **Replacement trigger:**
  - `pkg/ui/app` exposes scene rect/scroll queries and allows effectful/linear host resource integration inside `Runner` callbacks.

---

## UT-8: Native `disabled` Parameter on `View.button_box` / `View.button_styled` (`pkg/ui`)

- **Why it exists today:**
  - Blood `0.0.30`'s `pkg/ui` has **no** `disabled` parameter on `View.button_box` / `View.button_styled` (so disabled buttons cannot stay `Kind.Button` with message dispatch suppressed by the widget itself).
  - Blood `0.0.30` **does** expose the official `ui.DISABLED` accessibility flag (used by `ui.kit.button` on a non-interactive row).
- **Current mitigation in `shiro`:**
  - `action_button` (`src/ui/widgets/button.blood`) renders busy/disabled buttons (`Rescan`, `Clear`) as a non-clickable `open_row` with `disabled_btn_style` (no `on_click`, no hover/pressed feedback) and marks it with the official `v.describe(ui.DISABLED, "")` accessibility flag.
- **Replacement trigger:**
  - Upstream `pkg/ui` adds a `disabled` parameter directly to `View.button_box` / `View.button_styled`.
- **How to migrate:**
  1. Bump Blood / `pkg/ui`.
  2. Switch `action_button` to the native `disabled` parameter while keeping `disabled_btn_style`.

---

## UT-9: Official Programmatic Scroll API (`Scene.scroll_by` / `Scene.scroll_to` / `Cmds`)

- **Why it exists today:**
  - Blood `0.0.30`'s `pkg/ui` provides **no** public API to scroll an `open_scroll` / `View.scroll` container from code:
    - `Scene` exposes only read-only queries: `Scene.scroll_of` (`step.blood:517`), `Scene.scroll_range_of` (`routing/routes.blood:771`), `Scene.scroll_range`, and `Scene.scroll_range_below` (`routing/routes.blood:1132-1139`).
    - `Cmds` (`app.blood:52-184`) has no scroll command (`send`, `after`, `focus`, `animate`, `quit`, `fullscreen`, `set_enabled`, `revoke`, `retire` only).
    - `View` (`view.blood:723-961`) only declares scroll containers (`open_scroll`, `scroll`, `scroll_ctx`) with no programmatic offset control.
    - `Scene.eph` (`step.blood:138`) and `ui.engine.Ephemera.scroll_by` (`routing/ephemera.blood:530`) are internal engine state/helpers (not public `Scene`/`View` APIs), and `VList.scroll_to`/`scroll_by` (`slab/fenwick.blood:261-272`) apply only to contiguous gapless `VList` rows, not `open_scroll` webtoon canvases.
  - Relates to UT-2 (app-driven scroll upstream issues `#5881` / `#1390`).
- **Current status in `shiro`:**
  - Reader Webtoon keyboard scrolling (`j`/`Down`, `k`/`Up`) is **not** bound or listed in `shortcut_table()` so no dead shortcuts appear in Settings → Shortcuts or the `?` Help modal. No synthetic `Input.Wheel` or internal `scene.eph` workaround was added.
  - Entering Webtoon mode from a later page (`page_idx > 0`) opens at the top of the `open_scroll` strip (`scroll_y == 0.0`) because `pkg/ui` exposes no initial scroll offset or `Scene.scroll_to`. `shiro` tracks `webtoon_has_scrolled` so opening at the top without scrolling preserves the previous `reader_page_idx` and saved reading progress (leaving Webtoon without scrolling keeps the user on the same page). Once the user scrolls, visible pages load, and the page counter, scrubber, and saved progress follow the scroll position.
  - `View.on_click` is explicitly a no-op on `Kind.Scroll` (`pkg/ui/view.blood:1581`), so Webtoon tap-to-toggle-HUD is attached to the non-scroll parent `reader-root` stack behind `hud-layer` buttons (without interfering with `Kind.Scroll` wheel routing).
- **Replacement trigger:**
  - Upstream `pkg/ui` exposes an official programmatic scroll API (e.g., `Scene.scroll_by` / `Scene.scroll_to` or a `Cmds` scroll effect) for `open_scroll` containers.
- **How to migrate:**
  1. Bump Blood / `pkg/ui`.
  2. Add Webtoon-only `j`/`Down` (scroll down) and `k`/`Up` (scroll up) rows to `shortcut_table()` in `src/core/input/keymap.blood` and call the official scroll API in `apply_input_action` when `s.reader_mode is .Webtoon` (leaving Single and Spread modes unchanged).
  3. Add tests confirming scrolling only activates in Webtoon mode and both shortcut lists include the new entries.

---

## UT-10: Public Scrollbar Widget / Indicator API (`pkg/ui`) — `anomalyco/blood#485`

- **Why it exists today:**
  - Blood `0.0.30`'s `pkg/ui` exposes **no** public scrollbar widget, indicator, or scrollbar styling API for `View.scroll` / `View.open_scroll` / `View.open_list` (nothing in `pkg/ui/kit/`).
  - The only scrollbar code in `pkg/ui` is private (`priv`) inside the terminal emulator pane (`pkg/ui/terminal/render.blood:2115-2425`, `pkg/ui/terminal/session.blood:75,108,413-530`).
  - Public scroll APIs are limited to `View.{open_scroll, scroll, scroll_ctx}`, `View.open_list` + `ui.VList`, `Style.overscroll` (`.None | .Stretch`), `Style.scroll_fade_top: u8`, `ui.ScrollPhase`, and read-only `Scene.{scroll_of, scroll_range, scroll_range_below}`.
- **Current status in `shiro`:**
  - Waiting on upstream `anomalyco/blood#485`. No custom scrollbar built.
- **Replacement trigger:**
  - Upstream `anomalyco/blood#485` ships an official public scrollbar widget/indicator API in `pkg/ui`.
- **How to migrate:**
  1. Bump Blood / `pkg/ui`.
  2. Enable the official scrollbar API on scroll containers across `src/screens/*.blood` and `src/shell/*.blood`.

---

## UT-11: Focus-Within Outer Bar Styling, Themed `focus_for` Ring Color, & Non-Tabbable Click Target (`pkg/ui`)

- **Why it exists today:**
  - **No focus-within state or query in `View` / `Style`:** `pkg/ui/routing/projection.blood:399` explicitly documents `FOCUS` is never inherited across containers, `Style.inherit_hover` only propagates `HOVER`/`PRESS` downward to descendants (not upward to an outer bar), `Style` has no separate `focus_bg` / `focus_border` fields (folds `PRESS | FOCUS` into `pressed_*` in `pkg/ui/gpu/encode.blood:29`), and `View` exposes no `is_focused(id)` / `focus_within(id)` query (only `View.hovered`, `View.is_hovered`, `View.hover_within`). An outer search capsule therefore cannot swap its own themed fill/rim color while an inner `v.field` holds focus without coupling to `Scene.focused()` outside `View`.
  - **Hardcoded `focus_for` ring color:** `emit_surface` (`pkg/ui/gpu/encode.blood:990-1002`) paints the outset `1.5pt` focus ring (`FOCUS_OUTSET = 3.5pt`) using `theme_palette(theme).text` at `0.80` alpha (white on Dark, black on Light) instead of accepting a themed focus-ring color token (e.g. `ThemePalette.focus_ring`).
  - **No non-Tabbable click target flag:** `collect_hits` (`pkg/ui/routing/projection.blood:1203`) maps every clickable container (`View.on_click`) to `Hit.kind = .Button`, which `routes.blood:365` unconditionally pushes onto `tabs`. Making an outer search bar clickable via `v.on_click` so clicking its icon or padding focuses the inner `v.field` therefore adds an outer Tab stop right before the inner `v.field`.
- **Current status in `shiro`:**
  - `src/ui/widgets/search_input.blood` uses official `v.hover_within(bar_id)` for full-bar hover tint/rim matching `glassy_button_style`, `v.on_click` dispatching `cmds.focus(input_id)` so clicking anywhere on the bar focuses the field, and `focus_for: input_id` on the outer bar so `pkg/ui` natively draws its outset focus ring around the whole bar while typing. No workaround threading `Scene.focused()` into `View` styles was added.
- **Replacement trigger:**
  - Upstream `pkg/ui` adds `View.focus_within(id)` / `Style.focus_bg` + `Style.focus_border` (or upward focus-within inheritance), a configurable `focus_for` ring color token, and a way to make a wrapper delegate click-to-focus without adding a duplicate Tab stop.
- **How to migrate:**
  1. Bump Blood / `pkg/ui`.
  2. Update `search_input_bar_style` (`src/ui/theme/styles.blood`) and `search_input_bar` (`src/ui/widgets/search_input.blood`) to apply `p.focus_ring` to the outer bar rim/ring directly while `v.field` has focus and remove the extra outer Tab stop.

---

## UT-12: Multi-Script / CJK Font Fallback on Linux (`pkg/ui/linux`)

- **Why it exists today:**
  - `explicit_face` in `ui.Font` does **not** block font fallback. In `pkg/ui/slab/layout.blood:428` (`effective_face`) and `pkg/ui/paint_text.blood:62`, `explicit_face` only picks the face slot index (`if f.explicit_face || f.face != 0u8 { return f.face }`).
  - `v0.0.29` added **Linux color emoji fallback** (BGRA8 glyph atlas via `ui_fc_find_emoji`, `#13225`), **but** general text fallback on Linux remains hardcoded to a single face in **both** rendering and text measurement:
    - `pkg/ui/linux/text_linux.c:200-209` initializes `t->faces[0..3]` from `sans-serif`, `UI_FACE_MONO`/`UI_FACE_TABULAR_MONO` from `monospace`, `UI_FACE_LIGHT` from `sans-serif` light, and a **single** `t->fallback` strictly to exact family `"DejaVu Sans"`, else exact family `"Noto Sans"`, else `t->faces[0]`.
    - `pkg/ui/linux/wgpu_linux.c:2479-2485` duplicates the exact same single `g_measure.fallback` lookup (`"DejaVu Sans"`, else `"Noto Sans"`, else `sys_faces[0]`) for layout width measurement.
    - Neither file calls Fontconfig's `FcFontSort` / `FcCharSet` to resolve per-codepoint fallback fonts.
    - When the primary face returns `gid == 0`, `shape()` (`pkg/ui/linux/text_linux.c:483`) and measurement (`pkg/ui/linux/wgpu_linux.c:2598`) check **only** that single `fallback` face via `FT_Get_Char_Index` (and use raw `FT_Load_Glyph` advance without HarfBuzz shaping on the fallback font). `emit_line()` (`pkg/ui/linux/text_linux.c:584`) also resolves the ellipsis glyph (`U+2026`) solely from the primary face.
  - Because neither `DejaVu Sans` (`DejaVuSans.ttf`) nor `Noto Sans` (`NotoSans.ttf`) contains CJK glyphs, every Japanese, Korean, Simplified Chinese, and Traditional Chinese character renders as a `.notdef` tofu box (`□`) on Linux even when CJK fonts are installed (`NotoSansCJK-VF.otf.ttc`, `NotoSerifCJK-VF.otf.ttc`, `unifont`).
- **Cross-platform scope:**
  - **macOS (`pkg/ui/mac/metal_mac.m:1571`):** Uses CoreText `CTLineCreateWithAttributedString` (automatic OS font cascading).
  - **Windows (`pkg/ui/win/text_win.c:976,1459`):** Uses DirectWrite `IDWriteFactory3::GetSystemFontFallback` + `IDWriteFontFallback::MapCharacters`.
  - **Linux:** Only backend with a hardcoded single fallback face and no system fallback chain.
- **Why `Window.font` is not a clean workaround:**
  - `Window.font(face, spec, weight)` (`pkg/ui/window/shell.blood:821`) only binds **primary** user face slots (`face >= UI_FACE_USER`, `16..=255`). `FALLBACK_SLOT` (`UI_FACE_SLOTS = 256u`, `pkg/ui/linux/text_linux.c:47`) is private and cannot be configured from Blood.
  - Replacing the primary face with a single CJK font would alter Latin glyphs and metrics, hardcode a family name instead of using system Fontconfig fallback, and pin one regional Han variant across JP/KR/SC/TC titles.
- **Minimal reproduction:**
  - Render any `View.text_styled` / `View.text_box` string on Linux (e.g., `ui.SurfaceMode.Headless { scale: ui.BackingScale.Scale1x }`) with `DejaVu Sans` or `Noto Sans` as `sans-serif`:
    - Japanese: `転生したらスライムだった件`
    - Korean: `나 혼자만 레벨업`
    - Simplified Chinese: `进击的巨人 · 一人之下`
    - Traditional Chinese: `進擊的巨人 · 臺灣幽遊白書`
    - Latin control: `Vagabond (Latin)`
  - Verify Fontconfig has CJK fonts (`fc-match ":charset=8ee2"` → `Noto Sans CJK KR` in `NotoSansCJK-VF.otf.ttc`, `index=262145`) while `fc-list "DejaVu Sans:charset=8ee2"` and `fc-list "Noto Sans:charset=8ee2"` are empty (likewise for `U+B098`, `U+8FDB`, `U+9032`).
  - Observed: Latin renders cleanly; all JP/KR/SC/TC glyphs render as `□` boxes in Library, Continue, Detail, and Command Palette.
- **NixOS note:**
  - `noto-fonts-cjk-sans-2.004` and `noto-fonts-cjk-serif-2.003` are already installed on this host; no NixOS change can fix Linux fallback cleanly without overriding `sans-serif` globally (which changes Latin rendering). On fresh NixOS machines, declare `fonts.packages = with pkgs; [ noto-fonts-cjk-sans ];` once upstream implements Fontconfig fallback.
- **Current status in `shiro`:**
  - No workaround, no `pkg/` patch, no hardcoded font path, and no image-rendered text. Upstream issue link pending (draft prepared for maintainer to file).
- **Replacement trigger:**
  - Upstream `pkg/ui/linux` adds per-codepoint Fontconfig fallback (`FcFontSort` / `FcCharSet` with HarfBuzz shaping and variable/TTC face-index support) in both `text_linux.c` and `wgpu_linux.c` (plus fallback-aware ellipsis lookup in `emit_line`), or exposes an official fallback-chain API.
- **How to migrate:**
  1. Bump Blood / `pkg/ui` in `flake.nix`.
  2. Re-render headless screenshots of Library, Continue, Detail, and Command Palette with JP, KR, SC, TC, and Latin titles to verify all four CJK scripts render cleanly while Latin text stays unchanged.
  3. Check both dark (Blood) and light (Pink Bliss) themes and verify wrapping/truncation widths match rendered glyphs.
