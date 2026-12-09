#!/bin/bash
THEME=$1

if [[ "$THEME" != "dark" && "$THEME" != "light" ]]; then
    echo "Usage: switch.sh [dark|light]"
    exit 1
fi

# Save the active theme
echo "$THEME" > ~/.config/themes/active

# Load colors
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
    -e "s/@SEL_TEXT@/$SEL_TEXT/g" \
    -e "s/@FG_DIM@/$FG_DIM/g" \
    ~/.config/wofi/style.css.template > ~/.config/wofi/style.css

# 4. Generate Sway Window Borders
cat << SWAY_EOF > ~/.config/sway/colors
client.focused $FG $BG $FG $FG $FG
client.focused_inactive $FG_DIM $BG $FG_DIM $FG_DIM $FG_DIM
client.unfocused $FG_DIM $BG $FG_DIM $FG_DIM $FG_DIM
SWAY_EOF
client.focused $FG $BG $FG $FG $FG
client.focused_inactive $FG_DIM $BG $FG $FG $FG
client.unfocused $FG_DIM $BG $FG $FG $FG
SWAY_EOF

# 5. Generate Foot Config
BG_CLEAN=${BG//#/}
FG_CLEAN=${FG//#/}
sed -e "s/@BG@/$BG_CLEAN/g" \
    -e "s/@FG@/$FG_CLEAN/g" \
    ~/.config/foot/foot.ini.template > ~/.config/foot/foot.ini

# 5.3 Generate GTK Theme
if [ "$THEME" = "dark" ]; then
    GTK_THEME="adw-gtk3-dark"
    GTK_PREFER_DARK="1"
    GS_COLOR_SCHEME="prefer-dark"
else
    GTK_THEME="adw-gtk3"
    GTK_PREFER_DARK="0"
    GS_COLOR_SCHEME="prefer-light"
fi
cat << GTK_EOF > ~/.config/gtk-3.0/settings.ini
[Settings]
gtk-theme-name=$GTK_THEME
gtk-icon-theme-name=papirus-icon-theme
gtk-font-name=IBM Plex Sans 10
gtk-cursor-theme-name=Adwaita
gtk-cursor-theme-size=24
gtk-application-prefer-dark-theme=$GTK_PREFER_DARK
GTK_EOF
cat << GTK_EOF > ~/.config/gtk-4.0/settings.ini
[Settings]
gtk-theme-name=$GTK_THEME
gtk-icon-theme-name=papirus-icon-theme
gtk-font-name=IBM Plex Sans 10
gtk-cursor-theme-name=Adwaita
gtk-cursor-theme-size=24
gtk-application-prefer-dark-theme=$GTK_PREFER_DARK
GTK_EOF
gsettings set org.gnome.desktop.interface gtk-theme "$GTK_THEME"
gsettings set org.gnome.desktop.interface color-scheme "$GS_COLOR_SCHEME"

# 5.4 Generate Yazi Theme
sed -e "s/@BG@/$BG/g" \
    -e "s/@FG@/$FG/g" \
    -e "s/@FG_DIM@/$FG_DIM/g" \
    ~/.config/yazi/theme.toml.template > ~/.config/yazi/theme.toml

# 5.5 Generate Mako Config
sed -e "s/@BG@/$BG/g" \
    -e "s/@FG@/$FG/g" \
    ~/.config/mako/config.template > ~/.config/mako/config
makoctl reload 2>/dev/null || true

# 6. Reload UI
swaymsg reload
killall waybar 2>/dev/null || true
swaymsg exec waybar
pkill foot 2>/dev/null || true


# --- Dynamic Cursor Theme Switching ---
if [ "$THEME" = "dark" ]; then
    # Dark mode -> Classic (black) cursor
    gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Classic'
    sed -i 's/seat seat0 xcursor_theme .*/seat seat0 xcursor_theme Bibata-Modern-Classic 24/' ~/.config/sway/config
else
    # Light mode -> Ice (white) cursor
    gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Ice'
    sed -i 's/seat seat0 xcursor_theme .*/seat seat0 xcursor_theme Bibata-Modern-Ice 24/' ~/.config/sway/config
fi
swaymsg seat seat0 xcursor_theme "$([ "$THEME" = "dark" ] && echo 'Bibata-Modern-Classic' || echo 'Bibata-Modern-Ice')" 24
