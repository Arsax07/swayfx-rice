#!/bin/bash
OPTIONS="󰌾  Lock\n󰍃  Logout\n󰜉  Reboot\n󰐥  Shutdown"
CHOSEN=$(echo -e "$OPTIONS" | wofi --dmenu --prompt "Power Menu" --width 300 --lines 4)
case "$CHOSEN" in
    *Lock) ~/.config/sway/lock.sh ;;
    *Logout) swaymsg exit ;;
    *Reboot) systemctl reboot ;;
    *Shutdown) systemctl poweroff ;;
esac
