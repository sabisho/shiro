# Upstream `pkg/ui` Tracking TODOs

This file tracks temporary workarounds where Blood `0.0.25`'s vendored `pkg/ui` (identical to `0.0.24` — zero `pkg/` or `std/` changes shipped in `v0.0.25`) does not yet ship an official cross-platform API. When upstream Blood adds each official capability, delete the temporary code and migrate cleanly.

---

## UT-1: Native Linux / Mobile Folder Picker (`ui.desktop.open_files`)

- **Why it exists today:**
  - `pkg/ui/desktop/mac/desktop_mac.m` implements real native `NSOpenPanel` (Finder) on macOS.
  - `pkg/ui/desktop/win/desktop_win.c` implements real native `IFileOpenDialog` (Explorer) on Windows.
  - `pkg/ui/desktop/desktop_stub.c` unconditionally returns `BLOOD_DESKTOP_ERR_UNSUPPORTED` on Linux (no XDG `org.freedesktop.portal.FileChooser` backend in Blood `0.0.25`).
  - `pkg/ui/desktop/system.blood` only targets `macos`, `linux`, and `windows` (no Android `ACTION_OPEN_DOCUMENT_TREE` or iOS `UIDocumentPickerViewController` yet).
- **Temporary code to remove when upstream ships:**
  - `src/platform/linux_portal.blood`
  - `src/platform/linux_portal_tests.blood`
  - `WorkerJob.PickFolder` / `WorkerResult.FolderPicked` / `dispatch_pick_folder_job` in `src/app/workers.blood` and `src/app/loop.blood` (Linux-only fallback arm when `ui.desktop.open_files` returns `Error.Unsupported`).
- **Replacement trigger:**
  - Upstream `pkg/ui/desktop` replaces `desktop_stub.c` with a native Linux `org.freedesktop.portal.FileChooser` implementation (and adds Android/iOS targets).
- **Fallback in `shiro` today:**
  - On Linux, if `ui.desktop.open_files` returns `.Unsupported` **and** `pick_folder_linux_portal` fails/is unavailable (e.g. Niri/wlroots without `xdg-desktop-portal-gtk`, `zenity`, or `kdialog`), `shiro` automatically opens the built-in in-app smoked-glass folder browser (`src/components/folder_picker.blood`) so adding folders always works.
- **How to migrate:**
  1. Bump Blood / `pkg/ui` in `flake.nix` and `pkg/ui/`.
  2. Delete `src/platform/linux_portal.blood` and `src/platform/linux_portal_tests.blood`.
  3. Call `ui.desktop.open_files(...)` directly for all platforms in `src/app/loop.blood` and remove `WorkerJob.PickFolder` / `WorkerResult.FolderPicked`.
  4. Re-verify `Add Manga Folder` on Linux (portal), macOS (Finder), Windows (Explorer), Android, and iOS.

---

## UT-2: Official Cross-Platform Momentum / Inertial Scrolling (`pkg/ui`)

- **Why it exists today:**
  - Blood `0.0.25`'s `pkg/ui` has **no** app-side momentum/inertial scroll engine. `pkg/ui/routing/ephemera.blood:570-586` implements:
    - `Ephemera.scroll_by`: immediate snap (`Sprung.rest(to)`), zero velocity/deceleration.
    - `Ephemera.pan`: explicitly documents `"Momentum is the OS's: it sends more pans."`
  - On Linux Wayland, `pkg/ui/linux/wayland_linux.c:714-725` emits raw `EV_SCROLL` events **without** `phase`, `momentum_phase`, or `precise` bits (and `ptr_stop` / `ptr_discrete` are empty no-ops) — so Wayland neither coasts nor triggers `overscroll: .Stretch`.
  - Still open on upstream `dev` (post-`v0.0.25`): `#4204` (Linux Wayland touchpad momentum), `#4821` (mouse wheel glide), `#519` (iOS momentum), `#1633` (Android momentum), `#5881` / `#1390` (app-driven `v.scroll`). Merged on `dev` only: `#7590` (binds existing OS-driven fling momentum to its scroll target and absorbs stop tap).
- **Current official API used in `shiro`:**
  - `ui.Style { overscroll: .Stretch }` across scroll views (`src/views/library.blood`, `src/views/continue_view.blood`, `src/views/collections.blood`, `src/views/detail.blood`, `src/views/reader.blood`, `src/views/settings.blood`, `src/views/shell.blood`).
- **Replacement trigger:**
  - Upstream `pkg/ui` ships an official momentum/inertial scrolling API and updates `pkg/ui/linux/wayland_linux.c` (and X11 if needed) to emit `phase`, `momentum_phase`, and `precise` scroll lifecycle bits.
- **How to migrate:**
  1. Bump Blood / `pkg/ui` in `flake.nix` and `pkg/ui/`.
  2. Update `overscroll: .Stretch` / scroll view configuration across `src/views/*.blood` to enable the new official momentum scrolling API.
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
- **Current mitigation in `shiro`:**
  - Dedicated Page Worker lane caches the open `OpenCbz` + `DecodeScratch` across page turns (reads a chapter from disk once instead of once per page) and opens archives asynchronously off the UI thread.
- **Replacement trigger:**
  - Upstream `pkg/zip` adds a file-backed / `pread` streaming central-directory reader so scanning, cover extraction, and opening large CBZs never allocate the full archive in memory.
