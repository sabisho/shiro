# Upstream `pkg/ui` Tracking TODOs

This file tracks temporary workarounds where Blood `0.0.25`'s vendored `pkg/ui` (identical to `0.0.24` — zero `pkg/` or `std/` changes shipped in `v0.0.25`) does not yet ship an official cross-platform API. When upstream Blood adds each official capability, delete the temporary code and migrate cleanly.

---

## UT-1: Native Linux / Mobile File & Folder Picker (`ui.desktop.open_files`) — `anomalyco/blood#171`

- **Why it exists today:**
  - `pkg/ui/desktop/mac/desktop_mac.m` implements real native `NSOpenPanel` (Finder) on macOS.
  - `pkg/ui/desktop/win/desktop_win.c` implements real native `IFileOpenDialog` (Explorer) on Windows (single-type only: cannot mix files + dirs in one dialog).
  - `pkg/ui/desktop/desktop_stub.c` unconditionally returns `BLOOD_DESKTOP_ERR_UNSUPPORTED` on Linux (no XDG `org.freedesktop.portal.FileChooser` backend in Blood `0.0.25`).
  - `pkg/ui/desktop/system.blood` only targets `macos`, `linux`, and `windows` (no Android `ACTION_OPEN_DOCUMENT_TREE` or iOS `UIDocumentPickerViewController` yet).
- **Temporary code to remove when upstream ships:**
  - `src/platform/linux_portal.blood`
  - `src/platform/linux_portal_tests.blood`
  - Linux-only fallback arm when `ui.desktop.open_files` returns `Error.Unsupported`.
- **Replacement trigger:**
  - Upstream `anomalyco/blood#171` replaces `desktop_stub.c` with a native Linux `org.freedesktop.portal.FileChooser` implementation (and adds Android/iOS targets).
- **Policy:**
  - Never fall back to an in-app file browser (`folder_picker.blood` is removed). If no native picker portal is available on Linux, show a clear non-blocking toast error.
- **How to migrate:**
  1. Bump Blood / `pkg/ui` in `flake.nix` and `pkg/ui/`.
  2. Delete `src/platform/linux_portal.blood` and `src/platform/linux_portal_tests.blood`.
  3. Call `ui.desktop.open_files(...)` directly for all platforms and remove the Linux portal worker job.
  4. Re-verify adding files and folders on Linux (portal), macOS (Finder), Windows (Explorer), Android, and iOS.

---

## UT-2: Official Cross-Platform Momentum / Inertial Scrolling (`pkg/ui`)

- **Why it exists today:**
  - Blood `0.0.25`'s `pkg/ui` has **no** app-side momentum/inertial scroll engine. `pkg/ui/routing/ephemera.blood:570-586` implements:
    - `Ephemera.scroll_by`: immediate snap (`Sprung.rest(to)`), zero velocity/deceleration.
    - `Ephemera.pan`: explicitly documents `"Momentum is the OS's: it sends more pans."`
  - On Linux Wayland, `pkg/ui/linux/wayland_linux.c:714-725` emits raw `EV_SCROLL` events **without** `phase`, `momentum_phase`, or `precise` bits (and `ptr_stop` / `ptr_discrete` are empty no-ops) — so Wayland neither coasts nor triggers `overscroll: .Stretch`.
  - Still open on upstream `dev` (post-`v0.0.25`): `#4204` (Linux Wayland touchpad momentum), `#4821` (mouse wheel glide), `#519` (iOS momentum), `#1633` (Android momentum), `#5881` / `#1390` (app-driven `v.scroll`). Merged on `dev` only: `#7590` (binds existing OS-driven fling momentum to its scroll target and absorbs stop tap).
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
  - Unlike macOS Metal (`QUAD_FROST` multi-pass blur), Linux WGSL has **no** intra-window backdrop-blur pass over previously rendered app quads.
- **Current mitigation in `shiro`:**
  - Enhanced `ThemePalette.glass_rim_spec()` (`glow`, `sheen`, `corner`, `wash`), crisp `1pt` rims, and deeper Tablet slide-over drawer scrim (`0.58` dark / `0.36` light) for clean floating separation without blur.
- **Replacement trigger:**
  - Upstream `pkg/ui/linux` adds a real `QUAD_FROST` / Kawase or Gaussian backdrop-blur render pass in `wgpu_linux.c` + `shaders.wgsl.inc`.

---

## UT-4: Random-Access / Streaming Archive Reader in `pkg/zip`

- **Why it exists today:**
  - Blood `0.0.25`'s `zip.Archive` only exposes `from_bytes` / `from_bytes_with`, requiring the entire CBZ archive to be read into RAM via `std.sys.Fs.read` just to list pages, read `ComicInfo.xml`, or extract a single cover.
  - Inside `Archive.from_bytes_with` (`pkg/zip/zip.blood:241`), every entry's compressed payload is additionally copied via `zip_copy(data[start..entry_end])` into a separate `Vec<u8>`. Opening an archive therefore temporarily holds **~2× the archive size** in heap RAM during parse (e.g., ~1.66 GiB peak for an 832 MiB omnibus volume), and `Archive` holds ~1× the archive size for as long as it stays open.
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
  - `pkg/ui/window/caps.blood:23` reserves `CAP_FILE_DROP` (bit 17) as `CapState.Reserved` — no host backend implements file-drop event delivery yet.
  - On Wayland, `pkg/ui/linux/wayland_linux.c:253-276` passes `NULL` to `wl_data_offer_accept`, and `wl_clip_dd_motion` / `wl_clip_dd_drop` are empty no-ops.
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
- **Linux vector icons:** `pkg/ui/ui_icons.h` maps `v.system_symbol` names to crude Unicode glyphs on Linux (`folder` → `□`, `magnifyingglass` → `?`, `clock` → `o`, `slider.horizontal.3` → `≡`). `shiro` keeps `src/components/icons.blood` until `pkg/ui` ships a Linux vector icon set.
- **Element-anchored popovers:** `ui.kit.popover` / `menu_with` only align to viewport edges (`Top/Bottom/Left/Right` + `Start/Center/End`), not a trigger node's measured rect.
- **2-line ellipsis:** `View.text_box` clips by box height without ellipsis.

---

## UT-7: `ui.app.Runner` Restrictions for Imperative Host/Scene Integration (`pkg/ui/app`)

- **Why `run_shiro` keeps `ui.engine.RunDriver`:**
  - `ui.app.Runner.next` (`pkg/ui/app/runner.blood:2680`) requires `S: std.Storable`, `Msg: std.Clone + std.Storable`, and `update: |mut S, move Msg, mut ui.Cmds<Msg>| -> () from {}`.
  - `shiro` needs measured node rects (`scene.rect_of`) to anchor Library/Detail/Settings popovers beneath triggers, scroll offsets (`scene.scroll_of`) for Webtoon and Library pagination, direct `sh.upload_image` / `sh.release_image` GPU texture pool management, linear `LibraryDb` / `WorkerPool` handles, and `std.sys.Fs` / `Clock` / `Process` effects.
- **Replacement trigger:**
  - `pkg/ui/app` exposes scene rect/scroll queries and allows effectful/linear host resource integration inside `Runner` callbacks.

---

## UT-8: Native `disabled` Parameter on `View.button_box` / `View.button_styled` (`pkg/ui`)

- **Why it exists today:**
  - Blood `0.0.25`'s `pkg/ui` has **no** `disabled` parameter on `View.button_box` / `View.button_styled` (so disabled buttons cannot stay `Kind.Button` with message dispatch suppressed by the widget itself).
  - Blood `0.0.25` **does** expose the official `ui.DISABLED` accessibility flag (used by `ui.kit.button` at `pkg/ui/kit/button.blood:116` on a non-interactive row).
- **Current mitigation in `shiro`:**
  - `action_button` (`src/components/button.blood`) renders busy/disabled buttons (`Rescan`, `Clear`) as a non-clickable `open_row` with `disabled_btn_style` (no `on_click`, no hover/pressed feedback) and marks it with the official `v.describe(ui.DISABLED, "")` accessibility flag.
- **Replacement trigger:**
  - Upstream `pkg/ui` adds a `disabled` parameter directly to `View.button_box` / `View.button_styled`.
- **How to migrate:**
  1. Bump Blood / `pkg/ui`.
  2. Switch `action_button` to the native `disabled` parameter while keeping `disabled_btn_style`.

---

## UT-9: Official Programmatic Scroll API (`Scene.scroll_by` / `Scene.scroll_to` / `Cmds`)

- **Why it exists today:**
  - Blood `0.0.25`'s `pkg/ui` provides **no** public API to scroll an `open_scroll` / `View.scroll` container from code:
    - `Scene` exposes only read-only queries: `Scene.scroll_of` (`step.blood:416`), `Scene.scroll_range`, and `Scene.scroll_range_below` (`routing/routes.blood:893-900`).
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
  2. Add Webtoon-only `j`/`Down` (scroll down) and `k`/`Up` (scroll up) rows to `shortcut_table()` in `src/logic/input/keymap.blood` and call the official scroll API in `apply_input_action` when `s.reader_mode is .Webtoon` (leaving Single and Spread modes unchanged).
  3. Add tests confirming scrolling only activates in Webtoon mode and both shortcut lists include the new entries.

---

## UT-10: Public Scrollbar Widget / Indicator API (`pkg/ui`) — `anomalyco/blood#485`

- **Why it exists today:**
  - Blood `0.0.25`'s `pkg/ui` exposes **no** public scrollbar widget, indicator, or scrollbar styling API for `View.scroll` / `View.open_scroll` / `View.open_list` (nothing in `pkg/ui/kit/`).
  - The only scrollbar code in `pkg/ui` is private (`priv`) inside the terminal emulator pane (`pkg/ui/terminal/render.blood:2115-2425`, `pkg/ui/terminal/session.blood:75,108,413-530`).
  - Public scroll APIs are limited to `View.{open_scroll, scroll, scroll_ctx}`, `View.open_list` + `ui.VList`, `Style.overscroll` (`.None | .Stretch`), `Style.scroll_fade_top: u8`, `ui.ScrollPhase`, and read-only `Scene.{scroll_of, scroll_range, scroll_range_below}`.
- **Current status in `shiro`:**
  - Waiting on upstream `anomalyco/blood#485`. No custom scrollbar built.
- **Replacement trigger:**
  - Upstream `anomalyco/blood#485` ships an official public scrollbar widget/indicator API in `pkg/ui`.
- **How to migrate:**
  1. Bump Blood / `pkg/ui`.
  2. Enable the official scrollbar API on scroll containers across `src/screens/*.blood` and `src/shell/*.blood`.
