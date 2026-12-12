#!/usr/bin/env bash
# Pull latest live configs, scripts, SDDM theme, audio fix, and system files
# from this machine back into this dotfiles repository for committing.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }

info "Syncing user dotfiles into $REPO_DIR/home..."
cp -a "$HOME/.zshrc" "$HOME/.p10k.zsh" "$HOME/.face" "$REPO_DIR/home/"
cp -a "$HOME/.local/bin/msi-rgb-cycle" "$HOME/.local/bin/msi-rgb-patch-caelestia" "$REPO_DIR/home/.local/bin/"
cp -a "$HOME/.local/share/sddm-themes/caelestia-locklike/." "$REPO_DIR/home/.local/share/sddm-themes/caelestia-locklike/"

cp -a "$HOME/.config/alsa-card-profile/mixer/paths/analog-output-headphones.conf" \
    "$REPO_DIR/home/.config/alsa-card-profile/mixer/paths/"
cp -a "$HOME/.config/autostart/plasma-gtk4-catppuccin.desktop" \
    "$REPO_DIR/home/.config/autostart/"
cp -a "$HOME/.config/caelestia/"{cli.json,hypr-user.lua,hypr-vars.lua,shell.json,user-config.fish} \
    "$REPO_DIR/home/.config/caelestia/"
cp -a "$HOME/.config/caelestia/scripts/"{aesthetic-toggles.sh,keybinds-cheatsheet.py,keybinds-cheatsheet.rasi,keybinds-menu.py,launch-kitty.sh,switch-gtk4-theme.sh,sync-nautilus-icons.py,sync-sddm.sh,theme-menu.py} \
    "$REPO_DIR/home/.config/caelestia/scripts/"
cp -a "$HOME/.config/caelestia/templates/"{gtk4.css,kitty-caelestia.conf,rofi-colors.rasi} \
    "$REPO_DIR/home/.config/caelestia/templates/"
cp -a "$HOME/.config/gtk-4.0/"{gtk-catppuccin.css,settings-catppuccin.ini} \
    "$REPO_DIR/home/.config/gtk-4.0/"
cp -a "$HOME/.config/kitty/"{kitty.conf,mocha.conf} \
    "$REPO_DIR/home/.config/kitty/"
if [[ -d "$HOME/.config/quickshell/caelestia" ]]; then
    rm -rf "$REPO_DIR/home/.config/quickshell/caelestia"
    mkdir -p "$REPO_DIR/home/.config/quickshell"
    cp -a "$HOME/.config/quickshell/caelestia" "$REPO_DIR/home/.config/quickshell/"
fi
cp -a "$HOME/.config/systemd/user/"{caelestia-sddm-sync.path,caelestia-sddm-sync.service,msi-rgb-caelestia.path,msi-rgb-caelestia.service,msi-rgb-restore.service} \
    "$REPO_DIR/home/.config/systemd/user/"
cp -a "$HOME/.config/uwsm/env-hyprland" \
    "$REPO_DIR/home/.config/uwsm/"

info "Syncing system configs into $REPO_DIR/system/etc..."
cp -a /etc/pacman.d/hooks/99-msi-rgb-caelestia-preview.hook "$REPO_DIR/system/etc/pacman.d/hooks/"
cp -a /etc/sddm.conf.d/10-caelestia.conf "$REPO_DIR/system/etc/sddm.conf.d/"
cp -a /etc/udev/hwdb.d/99-msi-steelseries.hwdb "$REPO_DIR/system/etc/udev/hwdb.d/"
cp -a /etc/udev/rules.d/99-msi-rgb.rules "$REPO_DIR/system/etc/udev/rules.d/"

info "Done! Review changes with: git -C '$REPO_DIR' status && git -C '$REPO_DIR' diff"
