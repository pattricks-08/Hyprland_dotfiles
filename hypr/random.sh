#!/bin/bash

WALLPAPER_DIR="$HOME/.config/backgrounds"

IMG=$(find "$WALLPAPER_DIR" -maxdepth 1 -type f \
    \( -iname "*.png" -o -iname "*.jpg" -o -iname "*.jpeg" \) | shuf -n1)

if [ -z "$IMG" ]; then
    echo "No wallpapers found."
    exit 1
fi

echo "Setting wallpaper: $IMG"

hyprctl hyprpaper preload "$IMG"
hyprctl hyprpaper wallpaper "eDP-1,$IMG"
hyprctl hyprpaper unload unused
