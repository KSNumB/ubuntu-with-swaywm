# Sway desktop setup – how the config works

Last updated: 2026-11-17

The desktop is **Sway** (a tiling Wayland compositor) with a GNOME-like feel:
GNOME shortcuts, GNOME apps, and a dark neon-violet "Cyberpunk" theme.

## Quick start (fresh Ubuntu 24.04)

```sh
sudo apt-get install -y git
git clone https://github.com/KSNumB/ubuntu-with-swaywm.git
cd ubuntu-with-swaywm
./install.sh
```

Then log out and log in on a text console (Ctrl+Alt+F1–F5): sway starts
automatically. tty6 (Ctrl+Alt+F6) stays a plain shell for rescue.

To boot straight to the text login instead of the graphical one:
`sudo systemctl set-default multi-user.target`
(undo: `sudo systemctl set-default graphical.target`).

`install.sh` backs up any of your existing config files it replaces as
`<file>.bak-<date>`.

### Keeping the repo up to date

After changing config on the machine:

```sh
./sync.sh          # copy live files into home/ and wallpaper/
git add -A && git commit -m "..." && git push
```

## This repo

| Path | What |
|---|---|
| `home/` | Copies of the config files, same layout as `$HOME` |
| `wallpaper/` | Desktop background |
| `CHANGES.md` | Everything changed on this machine compared to stock Ubuntu 24.04 |
| `sync.sh` | Copies the live files from this machine into the repo (run before committing) |
| `install.sh` | Sets the desktop up on a fresh Ubuntu 24.04 (packages, files, wallpaper, settings) |
| `CLONE.md` | How to set up a second PC like this one (with a disk password at boot, no TPM unlock) |

## Files

| File | What it does |
|---|---|
| `~/.config/sway/config` | Main Sway config: keyboard, wallpaper, theme, shortcuts, top bar, autostart |
| `~/.config/sway/powermenu.sh` | Power menu (lock / log out / suspend / reboot / shut down), uses `fuzzel --dmenu` |
| `~/.config/sway/screenshot.sh` | Screenshots (`area` / `screen` / `window`) → `~/Bilder/Bildschirmfotos` + clipboard |
| `~/.config/waybar/config` | Bottom bar (dock): which modules exist, where they sit, what clicks do |
| `~/.config/waybar/style.css` | Bottom bar look (colors, borders, spacing) |
| `*.bak-*` | Backups made before bigger changes |

## Two bars

- **Top bar** = Sway's built-in `swaybar`. Workspaces on the left, date/clock on
  the right. Defined directly in the sway config in the `bar { ... }` block.
- **Bottom bar** = **Waybar**. The sway config only *starts* it:

  ```
  ### Bottom dock (Mac-style, see ~/.config/waybar/)
  exec waybar
  ```

  Everything else about it (layout, icons, colors) lives in `~/.config/waybar/`,
  **not** in the sway config.

## Bottom bar (Waybar)

Full width along the bottom of the screen, three areas:

| Area | Module(s) |
|---|---|
| Left | `custom/launcher` – app launcher (fuzzel) |
| Center | `wlr/taskbar` – open apps (click: focus, middle-click: close, right-click: fullscreen) |
| Right | `pulseaudio` (volume), `network`, `custom/settings` (GNOME Settings), `custom/power` (power menu) |

The placement is these three lines in `~/.config/waybar/config`:

```json
"modules-left":   ["custom/launcher"],
"modules-center": ["wlr/taskbar"],
"modules-right":  ["pulseaudio", "network", "custom/settings", "custom/power"],
```

To move an icon, move its name to another list. To add one, add its name to a
list and a block with the same name further down (see the existing
`"custom/settings": { ... }` for a simple example: an icon, a tooltip and an
`on-click` command).

Full width comes from `style.css`: the background/border is on `window#waybar`
(the whole bar) instead of on one module group, and `margin-bottom` is `0` in
the config.

## Sway config sections (`~/.config/sway/config`)

1. **Variables** – `$mod` = Super key, `$term` = gnome-terminal, `$menu` = fuzzel,
   `$lock`, `$shot`.
2. **Keyboard** – Swiss German layout (`ch`), num lock on.
3. **Output** – wallpaper.
4. **Idle** – suspend after 1 h (`swayidle`). No automatic screen lock (removed 2026-11-17; lock only manually with Super+L or the power menu).
5. **Notifications** – `mako`. **Clipboard history** – two `wl-paste --watch cliphist store`
   lines (text and images).
6. **Window opacity** – `for_window [app_id="..."] opacity 0.8` for "plain" apps
   (Files, Text Editor, Settings, terminals). Find an app id with
   `swaymsg -t get_tree | grep -E '"app_id"|"class"'`.
7. **Theme** – dark GTK theme via `gsettings`, color variables (`$violet`, `$bg`, …)
   and `client.*` lines for window border colors.
8. **Ubuntu/GNOME shortcuts** – see below.
9. **Sway tiling shortcuts** – layout, focus, workspaces, resize mode.
10. **Top bar** – `bar { ... }`.
11. **Autostart** – `exec waybar`, plus `include /etc/sway/config.d/*`
    (systemd/D-Bus environment, needed for gnome-terminal and portals).

`exec` runs once at login; `exec_always` runs again on every reload.

## Key shortcuts (Super = Windows key)

| Keys | Action |
|---|---|
| Super (tap), Super+A, Alt+F2 | App launcher |
| Ctrl+Alt+T, Super+Enter | Terminal |
| Super+E | Files |
| Super+Y | yazi terminal file manager (in foot, with image previews) |
| Super+V | Clipboard history (pick an entry → it's copied again, then Ctrl+V) |
| Alt+F4, Super+Shift+Q | Close window |
| Alt+Tab / Alt+Shift+Tab | Next / previous window |
| Super+Up, Alt+F10, Super+F | Fullscreen toggle |
| Super+Left/Right | Move window left/right |
| Super+Shift+arrows | Move window to another monitor |
| Super+Ctrl+arrows | Focus tiled window in that direction |
| Super+1…0 / Super+Shift+1…0 | Go to / move window to workspace 1–10 |
| Super+PageUp/PageDown, Ctrl+Alt+Left/Right | Previous / next workspace |
| Super+H / Super+Shift+H | "Minimize" (scratchpad) / show again |
| Super+R, Alt+F8 | Resize mode (arrows, Enter/Esc to leave) |
| Super+B / Super+Shift+V | Split horizontal / vertical |
| Super+S / Super+W / Super+T | Stacking / tabbed / toggle split layout |
| Super+Shift+Space | Floating toggle |
| Super+L | Lock screen |
| Print / Shift+Print / Alt+Print | Screenshot area / screen / window |
| Ctrl+Alt+Del, Super+Shift+E | Log out (with confirmation) |
| Super+Shift+C | Reload sway config |

## Terminal tools (bash)

| Keys / command | What |
|---|---|
| Ctrl+R | fzf: fuzzy search through command history |
| Ctrl+T | fzf: pick a file, its path is inserted at the cursor |
| Alt+C | fzf: pick a folder and `cd` into it |
| `y` | yazi; when you quit with `q` the shell stays in the folder you ended in |
| `ls` / `top` | aliases for `lsd` / `btop` |
| `cliphist wipe` | clear the clipboard history |

yazi basics: arrows or `h j k l` to move, Enter opens, Space selects, `y`/`x`/`p`
copy/cut/paste, `d` trash, `r` rename, `a` new file (end with `/` for a folder),
`/` find in folder, `s`/`S` search by name/content, `Z` jump to a folder with fzf, `.` hidden files,
`~` help, `q` quit.

## Applying changes

- **Sway config:** `Super+Shift+C` (reload).
- **Waybar style only:** `killall -SIGUSR2 waybar`.
- **Waybar config (modules, positions, margins):** restart it:
  `pkill -x waybar; swaymsg exec waybar`

## Changelog

- **2026-11-17** – Clipboard history (cliphist, Super+V); vertical split moved to
  Super+Shift+V. fzf key bindings in bash, yazi file manager (Super+Y / `y`).
  `install.sh` now also installs these. Backups: `~/.config/sway/config.bak-before-clipboard`,
  `~/.bashrc.bak-before-fzf`.

- **2026-11-17** – Automatic screen lock removed (swaylock rejected the domain
  password). Idle only suspends after 1 h; Super+L / power menu still lock.
  Added quick start, `install.sh` now also installs the GNOME apps used.
- **2026-11-17** – Bottom bar now spans the full screen width; launcher moved to
  the left corner, volume/network/settings/power to the right corner, open apps
  stay centered. Backups: `~/.config/waybar/*.bak-before-fullwidth`.
- **2026-11-16** – Cyberpunk theme, Waybar dock, power menu, window opacity
  (earlier backups: `config.bak-2026-11-16`, `config.bak-before-theme`).
