# camael-dotfiles

Personal dotfiles, custom scripts, and hardware fixes for **`camael`** — an **MSI GE75 Raider 9SE** (Intel UHD 630 + NVIDIA RTX 2060 Mobile) running **CachyOS (Arch Linux)** with a customized **[Caelestia Shell](https://github.com/caelestia-dots/caelestia)** + **Hyprland** setup (coexisting cleanly with KDE Plasma).

## What's Included

### 1. Caelestia Shell & Hyprland Customizations
- **Hyprland Lua overrides** (`home/.config/caelestia/hypr-user.lua`, `hypr-vars.lua`):
  - Omarchy-style keybinds (`Super + Space` launcher, `Super + K` searchable Rofi cheatsheet, `Super + W` close, `Super + V` float, `Super + Return` Kitty, etc.)
  - Stable hybrid-GPU DRM device resolution (`AQ_DRM_DEVICES` for Intel primary + NVIDIA secondary) in both `hypr-user.lua` and `home/.config/uwsm/env-hyprland`
- **Custom Caelestia scripts** (`home/.config/caelestia/scripts/`):
  - `keybinds-cheatsheet.py` + `keybinds-cheatsheet.rasi` — Material 3 searchable Rofi keybind launcher (`Super + K`)
  - `keybinds-menu.py` & `theme-menu.py` — Fuzzel menus for keybinds and themes
  - `aesthetic-toggles.sh` — Toggle dark/light mode, gaps, window opacity, and cursor zoom
  - `sync-sddm.sh` — Syncs active wallpaper, Material 3 `Colors.qml`, and `~/.face` avatar to `/var/lib/caelestia-sddm`
  - `sync-nautilus-icons.py` — Generates user-local Material 3 dynamic Papirus folder icons (`Caelestia-Folders`)
  - `switch-gtk4-theme.sh` + `autostart/plasma-gtk4-catppuccin.desktop` — Keeps GTK4/Nautilus dynamic under Hyprland while preserving Catppuccin/Breeze Dark in KDE Plasma
  - `launch-kitty.sh` — Launches Kitty with live Caelestia colors under Hyprland without altering Plasma's Catppuccin Mocha Kitty config
- **Custom templates** (`home/.config/caelestia/templates/`): `gtk4.css`, `kitty-caelestia.conf`, `rofi-colors.rasi`
- **Caelestia CLI config** (`home/.config/caelestia/cli.json`) with `sync-sddm.sh` postHook

### 2. MSI GE75 SteelSeries Per-Key RGB Keyboard + Hardware Cycle Button
- **`home/.local/bin/msi-rgb-cycle`** — Cycles modes (`caelestia` wallpaper-synced LED color, `default`, `aqua`, `chakra`, `disco`, `drain`, `freeway`, `rainbow-split`, `roulette`, `off`) with saturation tuning for physical LEDs, live wallpaper preview queue, and desktop notifications.
- **`system/etc/udev/rules.d/99-msi-rgb.rules`** — Grants non-root `hidraw` access to SteelSeries keyboard (`1038:1122`).
- **`system/etc/udev/hwdb.d/99-msi-steelseries.hwdb`** — Maps the dedicated SteelSeries RGB hardware button (scancode `0x8a`) to `KEY_PROG3` (`XF86Launch3`), bound in `hypr-user.lua` (`XF86Launch3` → next, `Shift + XF86Launch3` → prev, even while locked).
- **`home/.local/bin/msi-rgb-patch-caelestia`** + **`system/etc/pacman.d/hooks/99-msi-rgb-caelestia-preview.hook`** — Idempotently patches `/etc/xdg/quickshell/caelestia/services/Colours.qml` for live keyboard RGB preview while browsing wallpapers and automatically re-applies after `caelestia-shell` upgrades.
- **`home/.config/systemd/user/msi-rgb-*`** — Restores last RGB mode on login and syncs automatically when `scheme.json` changes.

### 3. MSI GE75 Headphone Audio Fix
- **`home/.config/alsa-card-profile/mixer/paths/analog-output-headphones.conf`** — User-level PipeWire/ALSA mixer path override changing `[Element Speaker]` from `volume = off` to `volume = zero`, fixing the recurring MSI GE75 headphone audio issue cleanly across package updates (no `/usr` edits required).

### 4. Custom SDDM Theme (`caelestia-locklike`), Terminal & Shell
- **`home/.local/share/sddm-themes/caelestia-locklike/`** + **`system/etc/sddm.conf.d/10-caelestia.conf`** + **`caelestia-sddm-sync.{path,service}`** — Material 3 Wayland SDDM greeter matching Caelestia's lockscreen with live wallpaper, palette, and `~/.face` avatar sync.
- **Kitty** (`home/.config/kitty/`), **Zsh + Powerlevel10k** (`home/.zshrc`, `home/.p10k.zsh`), and profile picture (`home/.face`).

## Quick Restore (Fresh Install)

```bash
git clone https://github.com/Xoviax/camael-dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

Useful installer flags:
- `./install.sh --dry-run` — Preview all actions without changing anything
- `./install.sh --skip-packages --skip-caelestia` — Re-apply only your custom configs, scripts, audio fix, RGB setup, and SDDM
- `./install.sh --skip-system` — Deploy user-space files only (no `sudo`)

## Keeping the Repo Updated

After making tweaks on the laptop, pull your live changes back into the repo:

```bash
cd ~/dotfiles
./sync-from-system.sh
git diff
git add -A && git commit -m "Update dotfiles" && git push
```
