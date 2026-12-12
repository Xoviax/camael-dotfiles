#!/usr/bin/env bash
# Restore script for camael (MSI GE75 Raider 9SE) Caelestia Shell dotfiles.
# Brings back upstream caelestia-dots + all custom overrides, scripts, SDDM theme,
# SteelSeries per-key RGB keyboard + cycle button, and the headphone audio fix.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
BACKUP_CREATED=0

SKIP_PACKAGES=0
SKIP_CAELESTIA=0
SKIP_SYSTEM=0
SKIP_RGB=0
SKIP_SDDM=0
DRY_RUN=0

usage() {
    cat <<'EOF'
Usage: ./install.sh [OPTIONS]

Options:
  --skip-packages    Skip installing extra Arch/AUR packages
  --skip-caelestia   Skip running `caelestia install` for upstream base dots
  --skip-system      Skip all sudo/system-level steps (udev, hwdb, pacman hook, SDDM)
  --skip-rgb         Skip MSI GE75 RGB keyboard venv, udev/hwdb, and Colours.qml patch
  --skip-sddm        Skip installing/enabling the caelestia-locklike SDDM theme
  --dry-run          Show actions without modifying files
  -h, --help         Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --skip-packages)  SKIP_PACKAGES=1 ;;
        --skip-caelestia) SKIP_CAELESTIA=1 ;;
        --skip-system)    SKIP_SYSTEM=1 ;;
        --skip-rgb)       SKIP_RGB=1 ;;
        --skip-sddm)      SKIP_SDDM=1 ;;
        --dry-run)        DRY_RUN=1 ;;
        -h|--help)        usage; exit 0 ;;
        *)                echo "Unknown option: $1" >&2; usage; exit 2 ;;
    esac
    shift
done

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }

run() {
    if [[ "$DRY_RUN" -eq 1 ]]; then
        printf '[dry-run] %s\n' "$*"
    else
        "$@"
    fi
}

backup_and_copy() {
    local src="$1"
    local dst="$2"
    local dst_dir
    dst_dir="$(dirname "$dst")"

    if [[ -e "$dst" && ! -L "$dst" ]]; then
        if [[ -L "$src" || -d "$dst" ]] || ! cmp -s "$src" "$dst"; then
            local rel="${dst#"$HOME/"}"
            if [[ "$DRY_RUN" -eq 1 ]]; then
                printf '[dry-run] backup %s -> %s/%s\n' "$dst" "$BACKUP_DIR" "$rel"
            else
                mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
                cp -a "$dst" "$BACKUP_DIR/$rel"
                BACKUP_CREATED=1
            fi
        fi
    fi

    run mkdir -p "$dst_dir"
    if [[ -L "$src" ]]; then
        run ln -sfn "$(readlink "$src")" "$dst"
    else
        run cp -a "$src" "$dst"
    fi
}

adapt_home_path() {
    local file="$1"
    if [[ "$HOME" != "/home/xoviax" && -f "$file" ]]; then
        if [[ "$DRY_RUN" -eq 1 ]]; then
            printf '[dry-run] rewrite /home/xoviax -> %s in %s\n' "$HOME" "$file"
        else
            sed -i "s|/home/xoviax|$HOME|g" "$file"
        fi
    fi
}

# 1. Install base & extra packages
if [[ "$SKIP_PACKAGES" -eq 0 ]]; then
    AUR_HELPER=""
    for helper in paru yay; do
        if command -v "$helper" >/dev/null 2>&1; then
            AUR_HELPER="$helper"
            break
        fi
    done

    mapfile -t EXTRA_PKGS < <(grep -vE '^\s*(#|$)' "$REPO_DIR/packages/extra-packages.txt")
    info "Installing extra packages (${#EXTRA_PKGS[@]} packages)..."
    if [[ -n "$AUR_HELPER" ]]; then
        run "$AUR_HELPER" -S --needed --noconfirm caelestia-cli "${EXTRA_PKGS[@]}"
    else
        warn "No AUR helper (paru/yay) found; installing official repo packages via pacman..."
        run sudo pacman -S --needed --noconfirm "${EXTRA_PKGS[@]}"
        warn "Install caelestia-cli from AUR manually before running 'caelestia install'."
    fi
fi

# 2. Install upstream caelestia-dots
if [[ "$SKIP_CAELESTIA" -eq 0 ]]; then
    if command -v caelestia >/dev/null 2>&1; then
        if [[ -f "$HOME/.local/state/caelestia/dots-state.json" ]]; then
            info "Upstream caelestia-dots already installed; skipping 'caelestia install' (run 'caelestia update' to update)."
        else
            info "Running upstream 'caelestia install'..."
            info "Tip: enabled components on this laptop are listed in packages/caelestia-components.txt"
            run caelestia install
        fi
    else
        warn "caelestia CLI not found; skipping upstream 'caelestia install'."
    fi
fi

# 3. Deploy user dotfiles, custom Caelestia overrides, scripts, templates, audio fix & SDDM theme source
info "Deploying user dotfiles into $HOME..."
while IFS= read -r -d '' src; do
    rel="${src#"$REPO_DIR/home/"}"
    dst="$HOME/$rel"
    backup_and_copy "$src" "$dst"
done < <(find "$REPO_DIR/home" \( -type f -o -type l \) -print0 | sort -z)

# Ensure script executables keep +x
for script in \
    "$HOME/.local/bin/msi-rgb-cycle" \
    "$HOME/.local/bin/msi-rgb-patch-caelestia" \
    "$HOME/.local/share/sddm-themes/caelestia-locklike/install-system.sh" \
    "$HOME/.config/caelestia/scripts/"*.sh \
    "$HOME/.config/caelestia/scripts/"*.py
do
    [[ -f "$script" ]] && run chmod +x "$script"
done

# Adapt hardcoded /home/xoviax paths if restoring under a different username
adapt_home_path "$HOME/.zshrc"
adapt_home_path "$HOME/.config/caelestia/cli.json"
adapt_home_path "$HOME/.local/bin/msi-rgb-patch-caelestia"

# 4. Restart audio stack so the headphone mixer path fix takes effect immediately
info "Applying MSI GE75 headphone audio fix (analog-output-headphones.conf)..."
if command -v systemctl >/dev/null 2>&1 && systemctl --user status pipewire.service >/dev/null 2>&1; then
    run systemctl --user restart wireplumber.service pipewire.service pipewire-pulse.service || true
fi

# 5. MSI GE75 SteelSeries per-key RGB keyboard setup
if [[ "$SKIP_RGB" -eq 0 ]]; then
    VENV_DIR="$HOME/.local/share/msi-perkeyrgb-venv"
    if [[ ! -x "$VENV_DIR/bin/msi-perkeyrgb" ]]; then
        info "Creating Python venv and installing msi-perkeyrgb..."
        run python3 -m venv "$VENV_DIR"
        run "$VENV_DIR/bin/pip" install --upgrade pip
        run "$VENV_DIR/bin/pip" install msi-perkeyrgb
    else
        info "msi-perkeyrgb venv already exists at $VENV_DIR"
    fi

    run mkdir -p "$HOME/.local/bin"
    run ln -sfn "$VENV_DIR/bin/msi-perkeyrgb" "$HOME/.local/bin/msi-perkeyrgb"

    if [[ "$SKIP_SYSTEM" -eq 0 ]]; then
        info "Installing system udev rule, hwdb keymap (RGB button), and pacman hook..."
        run sudo install -Dm644 "$REPO_DIR/system/etc/udev/rules.d/99-msi-rgb.rules" \
            /etc/udev/rules.d/99-msi-rgb.rules
        run sudo install -Dm644 "$REPO_DIR/system/etc/udev/hwdb.d/99-msi-steelseries.hwdb" \
            /etc/udev/hwdb.d/99-msi-steelseries.hwdb
        run sudo install -Dm644 "$REPO_DIR/system/etc/pacman.d/hooks/99-msi-rgb-caelestia-preview.hook" \
            /etc/pacman.d/hooks/99-msi-rgb-caelestia-preview.hook

        if [[ "$HOME" != "/home/xoviax" && "$DRY_RUN" -eq 0 ]]; then
            sudo sed -i "s|/home/xoviax|$HOME|g" /etc/pacman.d/hooks/99-msi-rgb-caelestia-preview.hook
        fi

        run sudo ln -sfn "$VENV_DIR/bin/msi-perkeyrgb" /usr/local/bin/msi-perkeyrgb
        run sudo systemd-hwdb update
        run sudo udevadm control --reload-rules
        run sudo udevadm trigger

        info "Patching Caelestia Colours.qml for live wallpaper preview RGB sync..."
        run sudo "$HOME/.local/bin/msi-rgb-patch-caelestia" || true
    fi
fi

# 6. SDDM Caelestia Locklike theme
if [[ "$SKIP_SDDM" -eq 0 && "$SKIP_SYSTEM" -eq 0 ]]; then
    info "Installing Caelestia Locklike SDDM theme (Wayland)..."
    run sudo "$HOME/.local/share/sddm-themes/caelestia-locklike/install-system.sh"
fi

# 7. Enable systemd user units
if command -v systemctl >/dev/null 2>&1; then
    info "Enabling systemd user units..."
    run systemctl --user daemon-reload || true
    if [[ "$SKIP_RGB" -eq 0 ]]; then
        run systemctl --user enable --now msi-rgb-caelestia.path || true
        run systemctl --user enable msi-rgb-restore.service || true
    fi
    if [[ "$SKIP_SDDM" -eq 0 ]]; then
        run systemctl --user enable --now caelestia-sddm-sync.path || true
    fi
fi

# 8. Refresh dynamic Material 3 Nautilus icons & SDDM sync if Caelestia state exists
if [[ -f "${XDG_STATE_HOME:-$HOME/.local/state}/caelestia/scheme.json" ]]; then
    info "Running sync-sddm.sh (SDDM + Nautilus Material 3 icons)..."
    run "$HOME/.config/caelestia/scripts/sync-sddm.sh" || true
fi

echo ""
info "Restore complete!"
if [[ "$BACKUP_CREATED" -eq 1 ]]; then
    info "Previous conflicting files were backed up to: $BACKUP_DIR"
fi
echo "Next steps on a fresh install:"
echo "  1. Place your wallpapers in ~/Pictures/Wallpapers and set one with: caelestia wallpaper -f <file>"
echo "  2. Reboot (or re-login) so uwsm env, udev/hwdb, and SDDM take full effect."
