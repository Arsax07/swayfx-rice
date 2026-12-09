#!/usr/bin/env bash
# Arch SwayFX rice: package installer + yay-bin setup
# Run this on a fresh Arch install that already has network and a sudo user.
#
# What it does:
#   1. Updates the system and installs build tools (base-devel, git)
#   2. Installs all repo packages for the stack (wallpaper tool: awww, formerly swww)
#   3. Installs yay-bin (prebuilt, avoids compiling Go on a 4 GB machine)
#   4. Installs SwayFX from the AUR with yay
#   5. Basic setup: zram, earlyoom, video group, user dirs, audio services
#
# What it does NOT do: write any desktop configs, touch networking, or enable
# greetd (enable greetd last, once sway works from the TTY).
#
# Usage: ./install.sh [-y|--yes]
#   -y, --yes   skip confirmation prompts (passes --noconfirm to pacman/yay)

set -Eeuo pipefail

# ---------- options ----------
ASSUME_YES=0
for arg in "$@"; do
  case "$arg" in
    -y|--yes) ASSUME_YES=1 ;;
    -h|--help)
      echo "Usage: $0 [-y|--yes]"
      echo "  -y, --yes   do not ask for confirmation (--noconfirm)"
      exit 0
      ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

if [[ $ASSUME_YES -eq 1 ]]; then
  PAC_FLAGS=(--noconfirm)
  YAY_FLAGS=(--noconfirm)
else
  PAC_FLAGS=()
  YAY_FLAGS=()
fi

# ---------- helpers ----------
log()  { printf '\n\033[1;34m==>\033[0m \033[1m%s\033[0m\n' "$*"; }
warn() { printf '\033[1;33mwarning:\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

trap 'die "failed at line $LINENO (command: $BASH_COMMAND)"' ERR

# ---------- sanity checks ----------
[[ $EUID -ne 0 ]] || die "Run this as your normal user, not root. It uses sudo when needed."
command -v pacman >/dev/null 2>&1 || die "pacman not found. This script is for Arch Linux."
command -v sudo   >/dev/null 2>&1 || die "sudo not found. Install and configure sudo first."

# ---------- package lists ----------
# awww is the upstream rename of swww. The Arch package is now "awww" and it
# provides/replaces "swww". Commands: awww-daemon, awww img (was swww-daemon, swww img).
SESSION_PKGS=(swaylock swayidle greetd greetd-tuigreet polkit-gnome)
UI_PKGS=(waybar wofi mako foot awww)
TOOL_PKGS=(yazi grim slurp wl-clipboard cliphist brightnessctl playerctl neovim)
SYSTEM_PKGS=(
  wayland xorg-xwayland
  pipewire wireplumber pipewire-pulse
  xdg-desktop-portal-wlr xdg-desktop-portal-gtk xdg-user-dirs
  qt6-wayland mesa mesa-utils
)
LOOK_PKGS=(adw-gtk-theme nwg-look papirus-icon-theme ttf-jetbrains-mono-nerd ttf-ibm-plex noto-fonts-emoji)
APP_PKGS=(firefox kdeconnect)
MEMORY_PKGS=(zram-generator earlyoom)

ALL_PKGS=(
  "${SESSION_PKGS[@]}" "${UI_PKGS[@]}" "${TOOL_PKGS[@]}"
  "${SYSTEM_PKGS[@]}" "${LOOK_PKGS[@]}" "${APP_PKGS[@]}" "${MEMORY_PKGS[@]}"
)

# ---------- plan + confirmation ----------
log "Plan"
cat <<EOF
  1. Full system update, then install base-devel and git
  2. Install ${#ALL_PKGS[@]} repo packages
  3. Install yay-bin from the AUR
  4. Install SwayFX from the AUR
  5. Set up zram, earlyoom, video group, user directories

greetd is installed but NOT enabled. Networking is not touched.
EOF

if [[ $ASSUME_YES -eq 0 ]]; then
  read -r -p $'\nContinue? [y/N] ' reply
  [[ $reply =~ ^[Yy]$ ]] || { echo "Aborted."; exit 0; }
fi

# ---------- step 1: update + build tools ----------
log "Step 1/5: updating the system and installing build tools"
sudo pacman -Syu "${PAC_FLAGS[@]}" --needed base-devel git

# ---------- step 2: repo packages ----------
log "Step 2/5: installing repo packages"

# Install only packages that exist, so one missing name does not abort everything.
INSTALL=()
MISSING=()
for pkg in "${ALL_PKGS[@]}"; do
  if pacman -Si "$pkg" >/dev/null 2>&1; then
    INSTALL+=("$pkg")
  else
    MISSING+=("$pkg")
  fi
done

if [[ ${#MISSING[@]} -gt 0 ]]; then
  warn "Not found in the repos (skipped): ${MISSING[*]}"
  warn "If awww is missing, check: pacman -Ss awww swww"
fi

sudo pacman -S "${PAC_FLAGS[@]}" --needed "${INSTALL[@]}"

# ---------- step 3: yay-bin ----------
log "Step 3/5: setting up yay-bin"
if command -v yay >/dev/null 2>&1; then
  echo "yay is already installed: $(yay --version | head -n1)"
else
  tmp="$(mktemp -d)"
  git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
  (cd "$tmp/yay-bin" && makepkg -si "${PAC_FLAGS[@]}")
  rm -rf "$tmp"
  echo "Installed: $(yay --version | head -n1)"
fi

# ---------- step 4: SwayFX ----------
log "Step 4/5: installing SwayFX from the AUR"
if pacman -Q swayfx >/dev/null 2>&1; then
  echo "swayfx is already installed."
else
  if pacman -Q sway >/dev/null 2>&1; then
    warn "Plain sway is installed. SwayFX conflicts with it; yay will ask to replace it."
  fi
  if ! yay -S --needed "${YAY_FLAGS[@]}" swayfx; then
    warn "SwayFX failed to build or install."
    warn "Try again later, or try: yay -S swayfx-git"
  fi
fi

if command -v sway >/dev/null 2>&1; then
  echo "Installed sway version: $(sway --version 2>/dev/null || echo unknown)"
  echo "Animations need SwayFX 0.6 or newer."
fi

# ---------- step 5: system setup ----------
log "Step 5/5: system setup"

# earlyoom
sudo systemctl enable --now earlyoom.service

# zram (half of RAM, compressed)
ZCONF=/etc/systemd/zram-generator.conf
if [[ -f $ZCONF ]]; then
  warn "$ZCONF already exists, leaving it unchanged."
else
  printf '[zram0]\nzram-size = ram / 2\n' | sudo tee "$ZCONF" >/dev/null
  sudo systemctl daemon-reload
  sudo systemctl start systemd-zram-setup@zram0.service \
    || warn "zram will start after a reboot."
fi

# brightnessctl without sudo
if ! id -nG "$USER" | grep -qw video; then
  sudo usermod -aG video "$USER"
  echo "Added $USER to the video group (log out and back in to apply)."
fi

# Documents, Pictures, Downloads, etc.
xdg-user-dirs-update

# Audio services for the user session
systemctl --user enable pipewire.socket pipewire-pulse.socket wireplumber.service 2>/dev/null \
  || warn "Could not enable PipeWire user services here. They normally start on their own."

# ---------- done ----------
log "Done"
cat <<'EOF'
Next steps:
  1. Reboot (applies zram and the video group).
  2. After login, check swap and memory:
       swapon --show
       free -m
  3. Confirm SwayFX version:
       sway --version
  4. Wallpaper tool is awww (formerly swww):
       awww-daemon &
       awww img /path/to/wallpaper.jpg
  5. Do NOT enable greetd yet. Enable it last, after sway works from the TTY:
       sudo systemctl enable greetd
  6. Pair kdeconnect later, then run:
       busctl --user tree org.kde.kdeconnect
EOF
