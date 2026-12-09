#!/bin/bash
OPTIONS="󰖨  Light Theme\n󰖔  Dark Theme"
CHOSEN=$(echo -e "$OPTIONS" | wofi --dmenu --prompt "Select Theme" --width 300 --lines 2)
case "$CHOSEN" in
    *Light*) ~/.config/themes/switch.sh light ;;
    *Dark*) ~/.config/themes/switch.sh dark ;;
esac
