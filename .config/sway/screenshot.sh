#!/bin/bash

# Ensure the Pictures directory exists
mkdir -p ~/Pictures

# Create a timestamped filename
FILENAME="$HOME/Pictures/Screenshot_$(date +%Y-%m-%d_%H-%M-%S).png"

# Check the argument passed by Sway
if [ "$1" == "area" ]; then
    # Select an area
    GEOMETRY=$(slurp)
    # If the user didn't press Esc (GEOMETRY is not empty)
    if [ -n "$GEOMETRY" ]; then
        grim -g "$GEOMETRY" "$FILENAME"
        notify-send "Screenshot Saved" "Saved to ~/Pictures/$(basename "$FILENAME")"
    fi
    
elif [ "$1" == "copy" ]; then
    # Select an area to copy
    GEOMETRY=$(slurp)
    if [ -n "$GEOMETRY" ]; then
        grim -g "$GEOMETRY" - | wl-copy
        notify-send "Screenshot Copied" "Area copied to clipboard"
    fi
    
else
    # Take a fullscreen screenshot
    grim "$FILENAME"
    notify-send "Screenshot Saved" "Saved to ~/Pictures/$(basename "$FILENAME")"
fi
