#!/usr/bin/env bash
timeStamp=$(date)
echo "triggered ${timeStamp}" >> /tmp/yubi-lock.log

XDG_RUNTIME_DIR="/run/user/$(id -u)"
export XDG_RUNTIME_DIR
WAYLAND_DISPLAY=$(ls "$XDG_RUNTIME_DIR" | grep wayland | head -n1)
export WAYLAND_DISPLAY

echo "runtime=${XDG_RUNTIME_DIR} display=${WAYLAND_DISPLAY}" >> /tmp/yubi-lock.log
sleep 1
pidof hyprlock || hyprlock
