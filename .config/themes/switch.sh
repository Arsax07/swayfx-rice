#!/bin/bash
THEME=$1

if [[ "$THEME" != "dark" && "$THEME" != "light" ]]; then
    echo "Usage: switch.sh [dark|light]"
    exit 1
fi

# Save active theme
echo "$THEME" > ~/.config/themes/active

# Load colors (including the new Yazi colors)
source ~/.config/themes/$THEME

# 1. Set Random Wallpaper
WALL_DIR="$HOME/wallpapers/$THEME"
WALLPAPER=$(find "$WALL_DIR" -type f \( -name "*.jpg" -o -name "*.png" \) 2>/dev/null | shuf -n 1)
if [[ -n "$WALLPAPER" ]]; then
    awww img "$WALLPAPER" --transition-type wipe --transition-duration 1
fi

# 2. Generate Waybar CSS
sed -e "s/@BAR_BG@/$BAR_BG/g" \
    -e "s/@BAR_FG@/$BAR_FG/g" \
    -e "s/@FG_DIM@/$FG_DIM/g" \
    ~/.config/waybar/style.css.template > ~/.config/waybar/style.css

# 3. Generate Wofi CSS
sed -e "s/@BG@/$BG/g" \
    -e "s/@FG@/$FG/g" \
    -e "s/@FG_DIM@/$FG_DIM/g" \
    -e "s/@SEL_TEXT@/$SEL_TEXT/g" \
    ~/.config/wofi/style.css.template > ~/.config/wofi/style.css

# 4. Generate Sway Window Borders
cat << SWAY_EOF > ~/.config/sway/colors
client.focused $FG $BG $FG $FG $FG
client.focused_inactive $FG_DIM $BG $FG_DIM $FG_DIM $FG_DIM
client.unfocused $FG_DIM $BG $FG_DIM $FG_DIM $FG_DIM
SWAY_EOF

# 5. Generate Mako Config
sed -e "s/@BG@/$BG/g" \
    -e "s/@FG@/$FG/g" \
    ~/.config/mako/config.template > ~/.config/mako/config
makoctl reload 2>/dev/null || true

# 6. Generate Yazi Theme (With the new Y_ variables)
sed -e "s/@BG@/$BG/g" \
    -e "s/@FG@/$FG/g" \
    -e "s/@FG_DIM@/$FG_DIM/g" \
    -e "s/@Y_BLUE@/$Y_BLUE/g" \
    -e "s/@Y_GREEN@/$Y_GREEN/g" \
    -e "s/@Y_RED@/$Y_RED/g" \
    -e "s/@Y_MAGENTA@/$Y_MAGENTA/g" \
    -e "s/@Y_CYAN@/$Y_CYAN/g" \
    -e "s/@Y_ORANGE@/$Y_ORANGE/g" \
    ~/.config/yazi/theme.toml.template > ~/.config/yazi/theme.toml

# 7. Generate Foot Config (Stripping the # for foot)
BG_CLEAN=${BG//#/}
FG_CLEAN=${FG//#/}
FG_DIM_CLEAN=${FG_DIM//#/}
sed -e "s/@BG@/$BG_CLEAN/g" \
    -e "s/@FG@/$FG_CLEAN/g" \
    -e "s/@FG_DIM@/$FG_DIM_CLEAN/g" \
    ~/.config/foot/foot.ini.template > ~/.config/foot/foot.ini

# 8. Reload UI
swaymsg reload
killall waybar 2>/dev/null || true
swaymsg exec waybar
pkill foot 2>/dev/null || true
