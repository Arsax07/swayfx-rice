#!/bin/bash

# 1. Extract the device ID directly from the busctl tree
# This grabs the 32-character ID from the path
DEVICE_ID=$(busctl --user tree org.kde.kdeconnect 2>/dev/null | grep -oP '(?<=devices/)[a-f0-9]+' | head -n 1)

# Exit if no device is connected
if [ -z "$DEVICE_ID" ]; then
    exit 0
fi

# 2. Query the battery level using busctl
BATT_RAW=$(busctl --user get-property org.kde.kdeconnect \
    /modules/kdeconnect/devices/$DEVICE_ID/battery \
    org.kde.kdeconnect.device.battery charge 2>/dev/null)

# 3. Extract the number (e.g., turns "u 85" into "85")
BATT=$(echo "$BATT_RAW" | awk '{print $2}')

# 4. Output the icon and percentage if we successfully got a number
if [ -n "$BATT" ]; then
    echo "󰾆 ${BATT}%"
else
    echo "󰂲"  # This is a disconnected phone icon
fi
