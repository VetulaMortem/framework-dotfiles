#!/bin/bash
service=$(systemctl --user status hypridle.service)
running=$(echo "${service}" | grep "Active:.*running" -c)

case ${running} in
	0)
		systemctl --user start hypridle.service
		notify-send "Hypridle toggled on" -a "Hyprland"
		;;
	1)
		systemctl --user stop hypridle.service
		notify-send "Hypridle toggled off" -a "Hyprland"
		;;
	*);;
esac
