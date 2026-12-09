#!/bin/bash

# 1. Read the active theme (defaults to dark if the file is missing)
THEME=$(cat ~/.config/themes/active 2>/dev/null || echo "dark")

# 2. Set the directory based on the theme
WALL_DIR="$HOME/wallpapers/$THEME"

# 3. Find images ONLY in that specific folder, strip the path, and sort
CHOSEN=$(find "$WALL_DIR" -type f \( -name "*.jpg" -o -name "*.jpeg" -o -name "*.png" -o -name "*.webp" \) | sed "s|$WALL_DIR/||" | sort | wofi --dmenu --prompt "Select $THEME Wallpaper" --width 400 --lines 10)

# 4. If you selected a file, apply it
if [ -n "$CHOSEN" ]; then
    awww img "$WALL_DIR/$CHOSEN" --transition-type wipe --transition-duration 1
fi
