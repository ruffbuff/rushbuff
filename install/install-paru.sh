#!/usr/bin/env bash
# Install paru AUR helper (run as root once on fresh Arch).
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run as root" >&2
  exit 1
fi

TARGET_USER="${SUDO_USER:-${RUSHBUFF_USER:-}}"
if [[ -z "$TARGET_USER" ]]; then
  echo "Set SUDO_USER or RUSHBUFF_USER" >&2
  exit 1
fi

TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
BUILD_DIR="${TARGET_HOME}/.cache/rushbuff-paru-build"

pacman -Sy --needed --noconfirm base-devel git

install -d "$BUILD_DIR"
chown "$TARGET_USER:$TARGET_USER" "$BUILD_DIR"

if command -v paru >/dev/null 2>&1; then
  echo "paru already installed"
  exit 0
fi

sudo -u "$TARGET_USER" bash -c "
  set -euo pipefail
  cd '$BUILD_DIR'
  if [[ ! -d paru ]]; then
    git clone https://aur.archlinux.org/paru.git
  fi
  cd paru
  makepkg -si --noconfirm
"

echo "paru installed for $TARGET_USER"
