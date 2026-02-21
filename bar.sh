#!/usr/bin/env bash

# ------------------------
# Lemonbar config
# ------------------------
BAR_HEIGHT=24
FONT="monospace-10"
BG="#222222"
FG="#FFFFFF"
LEMONBAR_BIN="$HOME/.config/i3/bar/lemonbar"

# ------------------------
# Check if Lemonbar is already running
# ------------------------
if pgrep -u "$USER" -x lemonbar >/dev/null; then
    echo "Lemonbar is already running. Exiting."
    exit 0
fi

# ------------------------
# Main loop
# ------------------------
while true; do
    # i3 workspaces
    WORKSPACES=$(i3-msg -t get_workspaces | jq -r '.[] | if .focused then "*\(.name)*" else .name end' | tr '\n' ' ')

    # Time
    TIME=$(date '+%H:%M')

    # CPU usage
    CPU=$(top -bn1 | grep "Cpu(s)" | awk '{usage=$2+$4; printf "%.0f%%", usage}')

    # Battery info
    BAT_PATH="/sys/class/power_supply/BAT0"

    if [ -d "$BAT_PATH" ]; then
        CAPACITY=$(cat $BAT_PATH/capacity)
        STATUS=$(cat $BAT_PATH/status)

        case $STATUS in
            Charging)
                BATTERY="CHR ${CAPACITY}%"
                ;;
            Discharging)
                BATTERY="BAT ${CAPACITY}%"
                ;;
            Full)
                BATTERY="FULL ${CAPACITY}%"
                ;;
            *)
                BATTERY="${CAPACITY}%"
                ;;
        esac
    else
        BATTERY="NoBat"
    fi

    # Brightness Info
    BRIGHT_PATH=$(ls /sys/class/backlight/ | head -n1)  # e.g., intel_backlight
    BRIGHTNESS=$(cat /sys/class/backlight/$BRIGHT_PATH/brightness)
    MAX=$(cat /sys/class/backlight/$BRIGHT_PATH/max_brightness)

    # Volume using pamixer
    VOL=$(pamixer --get-volume)          # returns number like 45
    MUTE=$(pamixer --get-mute)           # returns true or false
    
    if [ "$MUTE" = "true" ]; then
        VOL_DISPLAY="MUTED"
    else
        # Optional icons based on volume level
        if [ "$VOL" -lt 30 ]; then
            VOL_DISPLAY="� $VOL%"
        elif [ "$VOL" -lt 70 ]; then
            VOL_DISPLAY="� $VOL%"
        else
            VOL_DISPLAY="� $VOL%"
        fi
    fi
    
    # Calculate percentage
    BRIGHT_PCT=$((BRIGHTNESS * 100 / MAX))
    
    BRIGHT_DISPLAY="☀ $BRIGHT_PCT%"

    # Wifi Status
    # SSID=$(iwgetid -r)  # gets current connected SSID
    WIFI_SSID=$(nmcli -t -f ACTIVE,SSID dev wifi | grep '^yes' | cut -d: -f2)
    if [ -n "$SSID" ]; then
        WIFI_DISPLAY="$WIFI_SSID"
    else
        WIFI_DISPLAY="Disconnected"
    fi

    # Output for lemonbar
    echo "%{l}$WORKSPACES%{r} | BRI: $BRIGHT_PCT | VOl: $VOL | Wifi: $WIFI_DISPLAY | CPU: $CPU | $BATTERY | $TIME"

    sleep 1
done | $LEMONBAR_BIN -p -B "$BG" -F "$FG" -g x$BAR_HEIGHT -f "$FONT"
