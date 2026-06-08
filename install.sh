#!/usr/bin/env bash
# Rushbuff — one-shot installer for Arch Linux (minimal install + network required).
#
# Usage (after git clone):
#   chmod +x install.sh && ./install.sh
#
# Or with explicit user (e.g. from root shell):
#   RUSHBUFF_USER=myuser ./install.sh
#
# Optional: clone automatically if not inside repo:
#   RUSHBUFF_REPO=https://github.com/you/rushbuff.git ./install.sh
set -euo pipefail

RUSHBUFF_VERSION="0.1.0"
RUSHBUFF_REPO="${RUSHBUFF_REPO:-}"
RUSHBUFF_CLONE_DIR="${RUSHBUFF_CLONE_DIR:-${HOME}/rushbuff}"

log()  { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31mERROR:\033[0m %s\n' "$*" >&2; exit 1; }

ensure_repo() {
  if [[ -f "${BASH_SOURCE[0]}" ]]; then
    ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  else
    ROOT="$(pwd)"
  fi

  if [[ -f "$ROOT/themes/rushbuff-dark/niri/config.kdl" ]]; then
    return 0
  fi

  if [[ -z "$RUSHBUFF_REPO" ]]; then
    die "Not inside Rushbuff repo. Clone first:
  git clone <your-repo-url> rushbuff && cd rushbuff && ./install.sh

Or set RUSHBUFF_REPO=https://github.com/you/rushbuff.git"
  fi

  log "Cloning Rushbuff to ${RUSHBUFF_CLONE_DIR}..."
  git clone "$RUSHBUFF_REPO" "$RUSHBUFF_CLONE_DIR"
  cd "$RUSHBUFF_CLONE_DIR"
  ROOT="$RUSHBUFF_CLONE_DIR"
}

ensure_root() {
  if [[ "${EUID}" -ne 0 ]]; then
    if ! command -v sudo >/dev/null 2>&1; then
      die "Run as root or install sudo."
    fi
    log "Requesting root (sudo)..."
    exec sudo --preserve-env=RUSHBUFF_USER,RUSHBUFF_REPO,RUSHBUFF_CLONE_DIR \
      bash "$ROOT/install.sh" "$@"
  fi
}

detect_user() {
  TARGET_USER="${RUSHBUFF_USER:-${SUDO_USER:-}}"
  if [[ -z "$TARGET_USER" ]] && [[ -t 0 ]]; then
    read -r -p "Install Rushbuff for user [$USER]: " input_user
    TARGET_USER="${input_user:-$USER}"
  fi
  [[ -n "$TARGET_USER" ]] || die "Cannot detect user. Set RUSHBUFF_USER=yourname"
  id "$TARGET_USER" &>/dev/null || die "User not found: $TARGET_USER"
  TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
  TARGET_UID="$(id -u "$TARGET_USER")"
}

preflight() {
  [[ -f /etc/arch-release ]] || die "Rushbuff installer requires Arch Linux."
  command -v pacman >/dev/null 2>&1 || die "pacman not found."
  ping -c1 -W3 archlinux.org &>/dev/null || warn "Network check failed — pacman may fail."
}

install_packages() {
  log "Installing packages (official repos)..."
  pacman -Sy --needed --noconfirm \
    niri xwayland-satellite waybar mako swayidle swaylock fuzzel \
    kitty nemo micro \
    pipewire wireplumber wireplumber-mixer pavucontrol \
    bluez blueman networkmanager iwd \
    polkit udisks2 power-profiles-daemon \
    brightnessctl playerctl \
    xdg-desktop-portal-gtk xdg-desktop-portal-gnome \
    git curl nano wget base-devel \
    noto-fonts noto-fonts-emoji ttf-jetbrains-mono \
    adwaita-dark papirus-icon-theme
}

install_aur() {
  log "Installing paru + kando-bin (AUR)..."
  chmod +x "$ROOT/install/install-paru.sh"
  RUSHBUFF_USER="$TARGET_USER" "$ROOT/install/install-paru.sh"
  sudo -u "$TARGET_USER" paru -S --needed --noconfirm kando-bin
}

enable_system_services() {
  log "Enabling system services..."
  systemctl enable NetworkManager.service
  systemctl enable bluetooth.service
  systemctl enable power-profiles-daemon.service
  systemctl start NetworkManager.service 2>/dev/null || true
}

configure_power() {
  log "Configuring suspend + hibernate..."
  install -d /etc/systemd/sleep.conf.d /etc/systemd/logind.conf.d
  install -m 644 "$ROOT/install/system/sleep.conf.d/rushbuff.conf" \
    /etc/systemd/sleep.conf.d/rushbuff.conf
  install -m 644 "$ROOT/install/system/logind.conf.d/rushbuff.conf" \
    /etc/systemd/logind.conf.d/rushbuff.conf

  if ! swapon --show | grep -q .; then
    local ram_kb swap_mb
    ram_kb=$(grep MemTotal /proc/meminfo | awk '{print $2}')
    swap_mb=$(( ram_kb / 1024 + 2048 ))
    log "Creating /swapfile (${swap_mb}M) for hibernate..."
    fallocate -l "${swap_mb}M" /swapfile \
      || dd if=/dev/zero of=/swapfile bs=1M count="${swap_mb}" status=progress
    chmod 600 /swapfile
    mkswap /swapfile
    swapon /swapfile
    grep -q '/swapfile' /etc/fstab || echo '/swapfile none swap defaults 0 0' >> /etc/fstab
  else
    log "Swap already configured — skipping swapfile."
  fi
}

install_configs() {
  log "Installing Rushbuff theme and defaults..."
  install -d /etc/rushbuff/defaults /etc/skel/.config
  cp -a "$ROOT/themes/rushbuff-dark/." /etc/rushbuff/defaults/

  for dir in niri waybar kitty mako swayidle kando gtk-3.0; do
    cp -a "$ROOT/themes/rushbuff-dark/${dir}" /etc/skel/.config/
  done

  install -m 755 "$ROOT/bin/rushbuff" /usr/local/bin/rushbuff
  chmod +x "$ROOT/scripts/apply-configs.sh"

  log "Applying configs for ${TARGET_USER}..."
  sudo -u "$TARGET_USER" RUSHBUFF_THEME=rushbuff-dark "$ROOT/scripts/apply-configs.sh"
}

setup_user_session() {
  log "Setting up user audio session (PipeWire)..."
  loginctl enable-linger "$TARGET_USER" 2>/dev/null || true

  local runtime="/run/user/${TARGET_UID}"
  if [[ -d "$runtime" ]]; then
    sudo -u "$TARGET_USER" \
      XDG_RUNTIME_DIR="$runtime" \
      DBUS_SESSION_BUS_ADDRESS="unix:path=${runtime}/bus" \
      systemctl --user enable wireplumber.service 2>/dev/null || true
    sudo -u "$TARGET_USER" \
      XDG_RUNTIME_DIR="$runtime" \
      DBUS_SESSION_BUS_ADDRESS="unix:path=${runtime}/bus" \
      systemctl --user start wireplumber.service 2>/dev/null || true
  else
    warn "User session not active — after login run once:"
    warn "  systemctl --user enable --now wireplumber.service"
  fi
}

print_done() {
  cat <<EOF

╔══════════════════════════════════════════════════════════╗
║  Rushbuff ${RUSHBUFF_VERSION} installed for: ${TARGET_USER}
╚══════════════════════════════════════════════════════════╝

Manual steps (one-time):

  1. Create Kando menu named "Apps" (see docs/KANDO.md)
       kando &
     Then add apps in Kando settings.

  2. Start the desktop:
       dbus-run-session niri

  3. Verify:
       rushbuff doctor

Hotkeys:  Super+Space  app wheel   Super+T  terminal   Super+E  files

EOF
}

main() {
  ensure_repo
  ensure_root "$@"
  detect_user
  preflight

  echo ""
  log "Rushbuff installer v${RUSHBUFF_VERSION}"
  log "Target user: ${TARGET_USER}"
  echo ""

  install_packages
  install_aur
  enable_system_services
  configure_power
  install_configs
  setup_user_session
  print_done
}

main "$@"
