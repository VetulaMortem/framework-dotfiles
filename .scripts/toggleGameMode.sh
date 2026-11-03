#!/bin/bash
mode=$1
case "${mode}" in
	gaming)
		fw-fanctrl use aeolus
		powerprofilesctl set performance
		powerprofilesctl get
	;;
	battery)
		fw-fanctrl use lazy
		powerprofilesctl set power-saver
		powerprofilesctl get
	;;
        *)
		echo "What do you want?"
	;;
esac
