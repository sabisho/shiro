#!/usr/bin/env bash
set -euo pipefail

# Fails if any non-test file under src/screens/ or src/shell/ defines inline style values.
# Screens and shell chrome must reuse src/components/* and src/theme/styles.blood builders.

pattern='ui\.Style \{|ui\.Font \{|ui\.Color\.|ui\.Gradient \{|ui\.GlassRim \{|0x[0-9A-Fa-f]+'

if grep -rnE --exclude='*_tests.blood' "$pattern" src/screens/ src/shell/; then
  echo "error: inline style value found outside src/theme/ or src/components/" >&2
  exit 1
fi

echo "ok: no inline style values in src/screens/ or src/shell/"
