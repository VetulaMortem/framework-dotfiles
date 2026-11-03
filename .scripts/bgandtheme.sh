#!/bin/bash
hyprctl hyprpaper wallpaper 'eDP-1, '"$1"
"${HOME}"/.scripts/quickshell-themer.sh "$1"
"${HOME}"/.scripts/setwallpaper.sh
