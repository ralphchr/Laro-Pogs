#!/usr/bin/env bash
# Run only when the owner says to export.
#
# Exports the Windows build to build/windows/LaroPogs.exe (the .pck is embedded in the .exe).
# Usage: GODOT=/path/to/godot_console.exe bash tools/export.sh
# TEMPLATES_DIR overrides where the export templates are looked up (the default is the editor's).
set -euo pipefail
GODOT="${GODOT:-godot}"
VERSION="4.6.2.stable"
TEMPLATES_DIR="${TEMPLATES_DIR:-${APPDATA:-$HOME/.local/share}/Godot/export_templates/$VERSION}"

for template in windows_release_x86_64.exe windows_debug_x86_64.exe; do
  if [ ! -f "$TEMPLATES_DIR/$template" ]; then
    echo "ERROR: export template $template not found in $TEMPLATES_DIR" >&2
    echo "Install Godot $VERSION's export templates (Editor > Manage Export Templates)." >&2
    exit 1
  fi
done

mkdir -p build/windows
"$GODOT" --headless --path . --export-release "Windows Desktop" build/windows/LaroPogs.exe
