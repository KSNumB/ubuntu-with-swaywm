#!/bin/sh
# Copy the live config files from this machine into the repo.
# Run this after changing anything, then commit.
set -e
repo="$(cd "$(dirname "$0")" && pwd)"
home="$repo/home"

copy() {  # copy <path relative to $HOME>
    mkdir -p "$home/$(dirname "$1")"
    cp -p "$HOME/$1" "$home/$1"
}

copy .profile
copy .bashrc
copy .config/sway/config
copy .config/sway/powermenu.sh
copy .config/sway/screenshot.sh
copy .config/waybar/config
copy .config/waybar/style.css
copy .config/fuzzel/fuzzel.ini
copy .config/mako/config
copy .config/gtk-3.0/settings.ini
copy .config/gtk-4.0/gtk.css
copy .config/btop/btop.conf

mkdir -p "$repo/wallpaper"
cp -p /usr/share/backgrounds/sway/night-city-cp2077.jpg "$repo/wallpaper/"

echo "Synced into $repo"
