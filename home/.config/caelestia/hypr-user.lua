-- Hybrid GPU: resolve stable PCI symlinks to /dev/dri/card* (Aquamarine splits on ':')
-- Intel UHD 630 primary (eDP-1), NVIDIA RTX 2060 Mobile secondary (external outputs)
local function resolve_card(path)
    local p = io.popen("readlink -f " .. path)
    if not p then return nil end
    local res = p:read("*l")
    p:close()
    return res
end

local intel = resolve_card("/dev/dri/by-path/pci-0000:00:02.0-card")
local nvidia = resolve_card("/dev/dri/by-path/pci-0000:01:00.0-card")
if intel and nvidia then
    hl.env("AQ_DRM_DEVICES", intel .. ":" .. nvidia)
end
hl.env("TERMINAL", "kitty")

local scripts = os.getenv("HOME") .. "/.config/caelestia/scripts"

-- Interactive searchable keybind cheat sheet (Rofi)
hl.bind("SUPER + K", hl.dsp.exec_cmd(scripts .. "/keybinds-cheatsheet.py"))

-- Repo Omarchy tiling & screenshot binds
hl.bind("SUPER + J", hl.dsp.layout("togglesplit"))
hl.bind("SUPER + P", hl.dsp.window.pseudo())
hl.bind("ALT + Print", hl.dsp.exec_cmd("caelestia screenshot -r"))

-- Extra laptop tiling, aesthetics & zoom binds (rebound where needed to avoid repo conflicts)
hl.bind("SUPER + CTRL + F", hl.dsp.exec_cmd("hyprctl dispatch fullscreenstate 0 2"))
hl.bind("SUPER + CTRL + Tab", hl.dsp.focus({ workspace = "previous" }))
hl.bind("SUPER + CTRL + SHIFT + Space", hl.dsp.exec_cmd(scripts .. "/theme-menu.py"))
hl.bind("SUPER + ALT + Space", hl.dsp.exec_cmd("caelestia wallpaper -r")) -- moved from Super+Ctrl+Space (repo Media Play/Pause)
hl.bind("SUPER + SHIFT + Space", hl.dsp.exec_cmd("caelestia shell drawers toggle bar"))
hl.bind("SUPER + ALT + Comma", hl.dsp.exec_cmd("caelestia shell nexus open"))
hl.bind("SUPER + ALT + Backspace", hl.dsp.exec_cmd(scripts .. "/aesthetic-toggles.sh opacity")) -- moved from Super+Backspace (repo Session Menu)
hl.bind("SUPER + SHIFT + Backspace", hl.dsp.exec_cmd(scripts .. "/aesthetic-toggles.sh gaps"))
hl.bind("SUPER + CTRL + Z", hl.dsp.exec_cmd(scripts .. "/aesthetic-toggles.sh zoom-in"))
hl.bind("SUPER + CTRL + ALT + Z", hl.dsp.exec_cmd(scripts .. "/aesthetic-toggles.sh zoom-reset"))

-- SteelSeries keyboard RGB effect cycler (MSI GE75 Raider 9SE)
local rgb_cycle = os.getenv("HOME") .. "/.local/bin/msi-rgb-cycle"
hl.bind("XF86Launch3", hl.dsp.exec_cmd(rgb_cycle .. " next"), { locked = true })
hl.bind("SHIFT + XF86Launch3", hl.dsp.exec_cmd(rgb_cycle .. " prev"), { locked = true })

hl.on("hyprland.start", function()
    -- Enable Caelestia dynamic GTK4 theme + Material 3 folder icons (Nautilus) for Hyprland
    hl.exec_cmd("~/.config/caelestia/scripts/switch-gtk4-theme.sh caelestia")
end)
