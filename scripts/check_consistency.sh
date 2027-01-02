#!/usr/bin/env bash
set -euo pipefail

# Whole-app architecture consistency gate (docs/APP_ARCHITECTURE.md, Playbook B Phase 5).
# Enforces 5-module dependency boundaries and zero raw styling in Layer 6 screens/shell.

failed=0

fail_check() {
  echo "error: $1" >&2
  failed=1
}

# Strip single-line // comments before matching code patterns.
strip_comments() {
  sed 's|//.*$||' "$1"
}

check_dir_forbidden() {
  local label="$1"
  local pattern="$2"
  local exclude_tests="$3"
  shift 3
  local matches=""
  local find_args=("$@" -type f -name '*.blood')
  if [[ "$exclude_tests" == "no-tests" ]]; then
    find_args+=(! -name '*_tests.blood')
  fi
  for file in $(find "${find_args[@]}" | sort); do
    local hit
    hit=$(strip_comments "$file" | grep -nE "$pattern" || true)
    if [[ -n "$hit" ]]; then
      matches+="${file}:\n${hit}\n"
    fi
  done
  if [[ -n "$matches" ]]; then
    fail_check "$label"
    printf '%b' "$matches" >&2
  fi
}

# 1. Layer 6 inline style lint (screens/ and shell/, comment-stripped)
check_dir_forbidden \
  "inline style value found outside src/ui/theme/ or src/ui/widgets/" \
  'ui\.Style \{|ui\.Font \{|ui\.Color\.|ui\.Gradient \{|ui\.GlassRim \{|0x[0-9A-Fa-f]+' \
  no-tests \
  src/screens src/shell

# 2. Extra Layer 6 forbidden raw color / SVG / CSS literal checks
check_dir_forbidden \
  "raw color or SVG literal found in src/screens/ or src/shell/" \
  '#[0-9A-Fa-f]{6}\b|\brgba?\(|\bhsla?\(|<svg\b|</svg>|ui\.Color\.' \
  no-tests \
  src/screens src/shell

# 3. app-core firewall: zero UI and zero OS/FS/Env/Clock imports (including tests)
check_dir_forbidden \
  "ui.* or std.sys.* reference found in src/core/ (app-core must stay pure)" \
  '\bui\.|\bstd\.sys\.' \
  all \
  src/core

# 4. app-host firewall: zero UI imports (including tests)
check_dir_forbidden \
  "ui.* reference found in src/host/ (app-host must stay UI-free)" \
  '\bui\.' \
  all \
  src/host

# 5. app-ui firewall: zero domain symbols in src/ui/ (including widget and gallery tests)
check_dir_forbidden \
  "domain symbol found in src/ui/widgets/, src/ui/icons/, src/ui/shells/, src/ui/tokens/, or src/ui/gallery/" \
  '\b(NavDest|SettingsTab|SeriesCard|SeriesRow|ChapterRow|FolderRow|CollectionRow|AppState|AppMsg|brand_mark)\b' \
  all \
  src/ui/widgets src/ui/icons src/ui/shells src/ui/tokens src/ui/gallery

# 6. Widgets, shells, and Layer 5 components must use centralized style helpers (no raw ui.Style/Color/Gradient/Font structs)
check_dir_forbidden \
  "raw ui.Style/Color/Gradient/Font struct found in src/ui/widgets/, src/ui/shells/, or src/app/components/" \
  'ui\.Style \{|ui\.Color\.|ui\.Gradient \{|ui\.GlassRim \{|ui\.Font \{' \
  no-tests \
  src/ui/widgets src/ui/shells src/app/components

# 7. Pure TOML parser must stay free of host filesystem I/O
if strip_comments src/ui/theme/toml_loader.blood | grep -nE '\bstd\.sys\.'; then
  fail_check "std.sys.* reference found in pure src/ui/theme/toml_loader.blood"
fi

# 8. Worker pool must stay free of ui.* and ThemePalette
if strip_comments src/link/workers.blood | grep -nE '\bui\.|ThemePalette'; then
  fail_check "ui.* or ThemePalette reference found in src/link/workers.blood"
fi

# 9. Zero raw non-zero numeric layout/style prop literals or icon_* size literals in UI layers
#    (scoped strictly to layout/style props and icon_* calls; domain math floats remain allowed).
check_dir_forbidden \
  "raw non-zero layout/style or icon_* size literal found in UI layers" \
  '\b(gap|pad_x|pad_y|min_h|max_h|min_w|max_w|left|top|right|bottom)\s*:\s*([1-9][0-9]*(\.[0-9]+)?|0\.[0-9]*[1-9])\b|Insets\.(all|xy)\([^)]*\b([1-9][0-9]*(\.[0-9]+)?|0\.[0-9]*[1-9])\b|\.Fixed \{ pt:\s*([1-9][0-9]*(\.[0-9]+)?|0\.[0-9]*[1-9])\b|\bicon_[a-z_]+\([^)]*,\s*([1-9][0-9]*(\.[0-9]+)?|0\.[0-9]*[1-9])\b' \
  no-tests \
  src/screens src/shell src/app/components src/ui/widgets src/ui/shells src/ui/gallery

# 10. Zero direct v.button_box calls in screens, shell, or Layer 5 components (use ui_button / ui_menu_button)
check_dir_forbidden \
  "direct v.button_box call found in src/screens/, src/shell/, or src/app/components/ (use ui_button / ui_menu_button)" \
  '\bv\.button_box\(' \
  no-tests \
  src/screens src/shell src/app/components

# 11. One-way dependency: src/ui/ must never reference src/shell/ functions or types
check_dir_forbidden \
  "src/shell/ symbol referenced from src/ui/ (dependency direction must be one-way)" \
  '\b(shell_frame|ShellProps|shell_content_top_inset|shell_content_bottom_inset|shell_search_input_id|shell_content_root_id|switcher_modal|SwitcherProps)\b' \
  all \
  src/ui

# 12. One-way dependency: src/host/ must never reference src/link/ state, worker, or GPU pool symbols
check_dir_forbidden \
  "src/link/ symbol referenced from src/host/ (dependency direction must be one-way)" \
  '\b(AppState|AppMsg|WorkerPool|WorkerReceivers|TexCache|detail_props)\b' \
  all \
  src/host

# 13. One-way dependency: src/link/ must never reference src/screens/ or src/shell/ view/layout symbols
check_dir_forbidden \
  "src/screens/ or src/shell/ symbol referenced from src/link/ (dependency direction must be one-way)" \
  '\b(shell_frame|ShellProps|shell_content_top_inset|shell_content_bottom_inset|shell_search_input_id|shell_content_root_id|switcher_modal|SwitcherProps|settings_view|library_view|detail_view|reader_view|continue_view|collections_view|reader_effective_mode|library_menu_trigger_id|settings_menu_trigger_id|detail_more_button_id)\b' \
  no-tests \
  src/link

if [[ "$failed" -ne 0 ]]; then
  exit 1
fi

echo "ok: all architecture, module-boundary, and style consistency checks passed"
