# Known Bugs & Deferred Follow-Ups

This file tracks bugs and performance follow-ups intentionally **deferred** during the component-system refactor (which makes no visual or behavior changes).

## Picker
- **Picker click / Enter bug:** Selecting/activating entries via click or `Enter` in the picker flow needs reproduction and fix after the component refactor.
- **Linux XDG portal shutdown hang (`src/platform/linux_portal.blood`):** `std.sys.Process.run_status` runs with `timeout_ns: 0u64`; quitting `shiro` while the file/folder portal dialog is open can block `w_io.join_ok()` indefinitely until the dialog closes.
- **Archive file picker not yet wired to UI:** `pick_archive_file_linux_portal` exists in `src/platform/linux_portal.blood`, but there is no UI trigger for adding a standalone `.cbz`/`.zip` archive yet. On Windows, `IFileOpenDialog` cannot mix files and folders in one dialog (`UPSTREAM_TODOS.md` UT-1).

## Archive
- **7 archive warnings:** Deferred for investigation (reproduce against real archives and classify each warning as expected codec/metadata notice vs parser bug).
- **Full-archive RAM read in `pkg/zip` (`UPSTREAM_TODOS.md` UT-4):** Blood `0.0.25`'s `pkg/zip` only exposes `from_bytes` / `from_bytes_with`, so scanning or opening a CBZ loads the full archive into memory.

## Performance & Cleanup
- **`refresh_library_from_db(1500×7)` (~6.2 ms)** and **`refresh_grid_window` fuzzy search (~2.5 ms)** on dirty reloads.
- **Cold `1440×900` Library frame (`38.9 ms`)** in offscreen rendering (`768×1024`: `10.1 ms`, `390×844`: `2.9 ms`).
- **`MAX_THUMBS_PER_FRAME = 1`** was lowered from `2` after the `27.7 ms` burst measurement and has not yet been re-benchmarked.
- **Remaining lint warnings (`171` warnings, `10` advice):** mostly `silent_catch` / `empty_catch_swallow` and test-referenced `unwired_export` helpers.
