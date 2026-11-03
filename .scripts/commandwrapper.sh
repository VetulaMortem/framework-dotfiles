#!/bin/bash
command=$1
clients=$(hyprctl clients -j)
cleanClients=$(echo "${clients}" | jq '.[]')
initialClasses=$(echo "${cleanClients}" | jq '.initialClass')
relevantClasses=$(echo "${initialClasses}" | grep -E "gamescope|steam_app" -c)
if [[ ${relevantClasses} -eq 0 ]];then
	eval "${command}"
else
	notify-send "PROHIBITET EXECUTION"
fi
