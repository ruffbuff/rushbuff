#!/usr/bin/env bash
# Apply rushbuff-dark theme configs to the current user's ~/.config
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
THEME="${RUSHBUFF_THEME:-rushbuff-dark}"
SRC="${ROOT}/themes/${THEME}"

if [[ ! -d "$SRC" ]]; then
  echo "Theme not found: $SRC" >&2
  exit 1
fi

echo "Applying Rushbuff theme: ${THEME}"

install -d "$HOME/.config"

copy() {
  local from="$1" to="$2"
  install -d "$(dirname "$to")"
  install -m 644 "$from" "$to"
  echo "  -> $to"
}

copy "$SRC/niri/config.kdl"           "$HOME/.config/niri/config.kdl"
copy "$SRC/waybar/config.json"        "$HOME/.config/waybar/config.json"
copy "$SRC/waybar/style.css"          "$HOME/.config/waybar/style.css"
copy "$SRC/kitty/kitty.conf"          "$HOME/.config/kitty/kitty.conf"
copy "$SRC/mako/config"               "$HOME/.config/mako/config"
copy "$SRC/swayidle/config"           "$HOME/.config/swayidle/config"
copy "$SRC/kando/config.json"         "$HOME/.config/kando/config.json"
copy "$SRC/gtk-3.0/gtk.css"           "$HOME/.config/gtk-3.0/gtk.css"

if [[ -f "$SRC/gtk-3.0/settings.ini" ]]; then
  copy "$SRC/gtk-3.0/settings.ini" "$HOME/.config/gtk-3.0/settings.ini"
fi

echo ""
echo "Done. Start niri:  dbus-run-session niri"
echo "Or reload niri:   niri msg action load-config-file"
