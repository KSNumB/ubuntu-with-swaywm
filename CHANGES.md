# Changes compared to a stock Ubuntu 24.04 install

Base: Ubuntu 24.04 LTS desktop (GNOME). Installed 2026-10-22.
Last updated: 2026-12-04

Sections 1–4 are the desktop setup; this repo has every file needed to redo
them (see `install.sh`). Sections 5–7 are other system changes, listed for
completeness only.

## 1. Desktop: GNOME → Sway

| Change | Details |
|---|---|
| Sway installed as the desktop | `sway`, `swaybg`, `sway-backgrounds`, `foot` (2026-11-16) |
| Lock / idle | `swaylock`, `swayidle`: suspend after 1 h, no automatic lock (manual lock only) |
| Boots to a text login, no GDM | Default systemd target changed to `multi-user.target` (`sudo systemctl set-default multi-user.target`) |
| Sway starts automatically | Block added at the end of `~/.profile`: logging in on tty1–tty5 runs `sway` (log: `~/.local/state/sway.log`). tty6 stays a plain shell for rescue (Ctrl+Alt+F6) |
| GNOME is still installed | Can still be started; its own settings (Ubuntu dock at the bottom, extended; tiling assistant) are unchanged |

## 2. Desktop packages added

| Package | Used for |
|---|---|
| `waybar`, `fonts-font-awesome` | Bottom bar and its icons |
| `fuzzel` | App launcher and power menu |
| `mako-notifier` | Notifications |
| `grim`, `slurp`, `wl-clipboard` | Screenshots + clipboard |
| `brightnessctl`, `playerctl` | Brightness and media keys |
| `btop` | System monitor (`top` alias) |
| `lsd` | Nicer `ls` (`ls` alias) |
| `lm-sensors` | Temperature sensors |
| `cliphist` | Clipboard history (Super+V) (2026-11-17) |
| `fzf`, `fd-find` | Fuzzy finder: Ctrl+R / Ctrl+T / Alt+C in bash. `~/.local/bin/fd` → `/usr/bin/fdfind` symlink (2026-11-17) |
| `yazi` (snap, classic) | Terminal file manager (Super+Y, `y` in bash) (2026-11-17) |
| `ffmpegthumbnailer`, `poppler-utils`, `ripgrep`, `7zip`, `imagemagick` | Previews/search/archives in yazi (2026-11-17) |

## 3. Config files (all in `home/` in this repo)

| File | Change |
|---|---|
| `~/.config/sway/config` | New. Swiss keyboard, num lock, wallpaper, idle, theme colors, window opacity, GNOME-style + sway shortcuts, top bar, starts waybar, mako and the cliphist watchers |
| `~/.config/sway/powermenu.sh` | New. Lock / log out / suspend / reboot / shut down via fuzzel |
| `~/.config/sway/screenshot.sh` | New. Print-key screenshots to `~/Bilder/Bildschirmfotos` + clipboard |
| `~/.config/waybar/config`, `style.css` | New. Full-width bottom bar: launcher left, open apps center, volume/network/settings/power right |
| `~/.config/fuzzel/fuzzel.ini` | New. Neon-violet theme |
| `~/.config/mako/config` | New. Neon-violet notifications |
| `~/.config/gtk-3.0/settings.ini` | Dark theme `Yaru-purple-dark` |
| `~/.config/gtk-4.0/gtk.css` | New. Dark violet colors for libadwaita apps (Files, Settings, Text Editor) |
| `~/.config/btop/btop.conf` | btop settings (theme `TTY`) |
| `~/.profile` | Added sway autostart (see section 1) |
| `~/.bashrc` | Added at the end: `~/.local/bin` and `~/.fuelup/bin` in `PATH`, `alias ls='lsd'`, `alias top='btop'`, fzf key bindings (+ `FZF_*` using `fdfind`), `y()` function for yazi |

## 4. Wallpaper and GNOME settings

- Wallpaper `night-city-cp2077.jpg` added to `/usr/share/backgrounds/sway/`
  (copy in `wallpaper/`).
- gsettings: `color-scheme` = `prefer-dark`, `gtk-theme` = `Yaru-purple-dark`,
  `icon-theme` = `Yaru`, keyboard layout `ch`, num lock on.
- GNOME Terminal profile: custom dark colors (background `rgb(23,20,33)`).

## 5. Developer tools

| What | Details |
|---|---|
| Base tools | `openssh-server`, `curl`, `wget`, `git`, `vim`, `htop`, `net-tools` |
| Build tools | `build-essential`, `cmake`, `ninja-build`, `pkg-config`, `python3-pip`, `python3-venv` |
| Yocto build dependencies | `chrpath`, `cpio`, `diffstat`, `gawk`, `texinfo`, `socat`, `zstd`, `python3-git`, `python3-jinja2`, `python3-pexpect`, `python3-subunit`, `python3-websockets`, … (cache in `~/yocto_cache`) |
| Docker | `docker.io`, `docker-compose-v2`, user added to the `docker` group |
| Claude Code | apt repo `/etc/apt/sources.list.d/claude-code.list`, package `claude-code` |
| Snaps | `code` (VS Code), `bitwarden` (Firefox and others are Ubuntu defaults) |
| Fuel toolchain | `~/.fuelup`, `~/.forc` |
| .NET | `~/.dotnet` |

## 6. System / company setup

| What | Details |
|---|---|
| Kernel | HWE kernel `linux-generic-hwe-24.04` |
| Domain login | Joined to the company Active Directory: `realmd`, `sssd`, `adcli`, `krb5-user`, `oddjob-mkhomedir`, … |
| SSH server | `openssh-server` enabled |
| Language | German/Swiss spell checking (`hunspell-de-*`, `wswiss`, `wngerman`, `wogerman`); extra language packs (es, fr, it, pt, ru, zh) removed |
| Restricted extras | `ubuntu-restricted-addons` |
| Disk encryption | LUKS (`/dev/nvme0n1p3`), passphrase asked at boot (key slot 0). Automatic TPM unlock (Clevis + TPM2) was added 2026-11-16 and removed again 2026-12-04: key slot 1 unbound, `clevis*` and `tpm2-tools` purged, initramfs rebuilt. Policy: all PCs ask for the passphrase at boot |

## 7. Not in this repo (on purpose)

- `~/.ssh`, `~/.gitconfig`, `~/.bash_history`, `~/.claude*`: personal or secret.
- Domain join, disk encryption: machine-specific, must be set up again by hand
  (see [CLONE.md](CLONE.md)).
- `*.bak-*` backup files.
