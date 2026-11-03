#!/bin/bash
activeWS=$1
export XDG_RUNTIME_DIR="/run/user/1000"
export DBUS_SESSION_BUS_ADDRESS="unix:path=${XDG_RUNTIME_DIR}/bus"
instance=$(find /run/user/1000/hypr/*/hyprland.lock -type f -print0| xargs -0 -I% dirname % | xargs -I% basename % || true)
export HYPRLAND_INSTANCE_SIGNATURE="${instance}"
floating=0
total=0
while read -r client; do
	workspace=$(echo "${client}" | jq '.workspace.id')
	is_floating=$(echo "${client}" | jq '.floating')
	if [[ ${workspace} == "${activeWS}" ]];then
		((total++))
		if [[ "${is_floating}" == true || "${is_floating}" == 1 ]]; then
		    ((floating++))
		fi
	fi
done < <(hyprctl clients -j | jq -c '.[]' || true)
#notify-send $activeWS $floating
echo "${total}"" - ""${floating}"  | bc
