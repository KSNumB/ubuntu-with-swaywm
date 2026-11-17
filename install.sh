#!/bin/sh
# Set up this desktop on a fresh Ubuntu 24.04.
# Installs the packages, copies the config files into $HOME (existing files
# are backed up as *.bak-<date>), installs the wallpaper and applies the
# GNOME/GTK settings. Run as your normal user (it uses sudo where needed).
set -e

if [ "$(id -u)" = 0 ]; then
    echo "Run this as your normal user, not as root (it uses sudo itself)." >&2
    exit 1
fi
if ! grep -q 'VERSION_ID="24.04"' /etc/os-release 2>/dev/null; then
    echo "Warning: made for Ubuntu 24.04, this is: $(. /etc/os-release; echo "$PRETTY_NAME")" >&2
fi

repo="$(cd "$(dirname "$0")" && pwd)"
stamp="$(date +%Y-%m-%d)"

echo "== Packages"
sudo apt-get update
sudo apt-get install -y \
    sway swaybg swayidle swaylock sway-backgrounds foot \
    waybar fonts-font-awesome \
    fuzzel mako-notifier \
    grim slurp wl-clipboard jq libnotify-bin \
    brightnessctl playerctl \
    btop lsd lm-sensors \
    cliphist fzf fd-find \
    ffmpegthumbnailer poppler-utils ripgrep 7zip imagemagick \
    gnome-terminal nautilus gnome-text-editor gnome-control-center \
    yaru-theme-gtk yaru-theme-icon \
    wireplumber xdg-desktop-portal-wlr

echo "== yazi (terminal file manager, snap)"
sudo snap install yazi --classic
mkdir -p "$HOME/.local/bin"
ln -sf /usr/bin/fdfind "$HOME/.local/bin/fd"   # yazi and others look for "fd"

echo "== Config files"
cd "$repo/home"
find . -type f | while read -r f; do
    dest="$HOME/${f#./}"
    mkdir -p "$(dirname "$dest")"
    if [ -e "$dest" ] && ! cmp -s "$f" "$dest"; then
        cp -p "$dest" "$dest.bak-$stamp"
    fi
    cp -p "$f" "$dest"
done
chmod +x "$HOME/.config/sway/powermenu.sh" "$HOME/.config/sway/screenshot.sh"

echo "== Wallpaper"
sudo install -D -m 644 "$repo/wallpaper/night-city-cp2077.jpg" \
    /usr/share/backgrounds/sway/night-city-cp2077.jpg

echo "== GNOME/GTK settings"
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface gtk-theme 'Yaru-purple-dark'
gsettings set org.gnome.desktop.interface icon-theme 'Yaru'
gsettings set org.gnome.desktop.input-sources sources "[('xkb', 'ch')]"
gsettings set org.gnome.desktop.peripherals.keyboard numlock-state true

echo "== Boot to text login (sway starts from ~/.profile)"
echo "   Run this yourself if you want it:  sudo systemctl set-default multi-user.target"

echo "Done. Log in on a text console (tty1-5) and sway starts."
