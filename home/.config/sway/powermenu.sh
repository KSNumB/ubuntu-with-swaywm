#!/bin/sh
# Small power menu for the dock, uses fuzzel in dmenu mode.
choice=$(printf 'Sperren\nAbmelden\nBereitschaft\nNeustart\nAusschalten\n' | fuzzel --dmenu --lines 5 --width 18 --prompt '⏻  ')
case "$choice" in
    Sperren)      swaylock -f -c 0d0a14 ;;
    Abmelden)     swaymsg exit ;;
    Bereitschaft) systemctl suspend ;;
    Neustart)     systemctl reboot ;;
    Ausschalten)  systemctl poweroff ;;
esac
