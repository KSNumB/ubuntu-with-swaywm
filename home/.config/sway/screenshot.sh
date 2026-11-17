#!/bin/sh
# Screenshot helper for sway, similar to Ubuntu's Print-key behaviour.
# Usage: screenshot.sh area|screen|window
# Saves to ~/Bilder/Bildschirmfotos (XDG Pictures dir) and copies to the clipboard.

dir="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Pictures")/Bildschirmfotos"
mkdir -p "$dir"
file="$dir/Bildschirmfoto_$(date +%Y-%m-%d_%H-%M-%S).png"

case "$1" in
    area)
        geom="$(slurp)" || exit 0          # Esc cancels selection
        grim -g "$geom" "$file" ;;
    window)
        geom="$(swaymsg -t get_tree | jq -r '.. | select(.focused? == true) | .rect | "\(.x),\(.y) \(.width)x\(.height)"' | head -n1)"
        grim -g "$geom" "$file" ;;
    screen|*)
        output="$(swaymsg -t get_outputs | jq -r '.[] | select(.focused) | .name')"
        grim -o "$output" "$file" ;;
esac || exit 1

wl-copy --type image/png < "$file"
notify-send -i "$file" "Bildschirmfoto gespeichert" "$file"
