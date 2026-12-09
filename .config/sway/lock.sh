#!/bin/bash

# Ensure swaylock knows where to draw
export WAYLAND_DISPLAY=$(ls $XDG_RUNTIME_DIR/wayland-* | head -n 1 | xargs basename)

# Read the active theme
THEME=$(cat ~/.config/themes/active 2>/dev/null || echo "dark")
source ~/.config/themes/$THEME

# Prepare the wallpaper
WALLPAPER=$(awww query 2>/dev/null | grep -oP '(?<=image: )[^,]+' | head -n 1)
TEMP_WALL="/tmp/swaylock-dark.png"

if [ -n "$WALLPAPER" ] && [ -f "$WALLPAPER" ]; then
    if command -v magick >/dev/null 2>&1; then
        magick "$WALLPAPER" -fill black -colorize 75% "$TEMP_WALL"
    else
        convert "$WALLPAPER" -fill black -colorize 75% "$TEMP_WALL"
    fi
    BG_ARGS="-i $TEMP_WALL -s fill"
else
    BG_ARGS="-c 000000"
fi

# Strip the # from hex colors for swaylock
FG_CLEAN=${FG//#/}
BG_CLEAN=${BG//#/}

# Set the default ring color based on theme
if [ "$THEME" = "light" ]; then
    RING_COLOR="ffffff" # White in Light Mode
    KEY_HL_COLOR="000000" # Black segments while typing
else
    RING_COLOR="000000" # Black in Dark Mode
    KEY_HL_COLOR="ffffff" # White segments while typing
fi

# Define the state colors
COLOR_VER="$RING_COLOR" # Verifying stays black/white
COLOR_WRONG="ff1a1a"    # Vibrant Red
COLOR_CLEAR="c2a800"    # Dark Yellow

# Launch swaylock
swaylock -f $BG_ARGS \
    --font "IBM Plex Sans" \
    --indicator-radius 30 \
    --indicator-thickness 4 \
    --indicator-x-position 60 \
    --indicator-y-position 710 \
    --inside-color 00000000 \
    --ring-color "$RING_COLOR" \
    --key-hl-color "$KEY_HL_COLOR" \
    --bs-hl-color "$COLOR_WRONG" \
    --line-color 00000000 \
    --separator-color 00000000 \
    --text-color 00000000 \
    --ring-ver-color "$COLOR_VER" \
    --inside-ver-color 00000000 \
    --text-ver-color 00000000 \
    --ring-wrong-color "$COLOR_WRONG" \
    --inside-wrong-color 00000000 \
    --text-wrong-color 00000000 \
    --ring-clear-color "$COLOR_CLEAR" \
    --inside-clear-color 00000000 \
    --text-clear-color 00000000 \
    --line-ver-color 00000000 \
    --line-wrong-color 00000000 \
    --line-clear-color 00000000

# Clean up
[ -f "$TEMP_WALL" ] && rm -f "$TEMP_WALL"
