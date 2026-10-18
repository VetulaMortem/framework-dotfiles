-------------------
---- AUTOSTART ---- 
-------------------
hl.on("hyprland.start",function()
   hl.exec_cmd("hyprpm reload -n")
   hl.exec_cmd("sleep 1 && hyprctl reload")
   hl.exec_cmd("wl-paste --type text --watch cliphist store # Stores only text data")
   hl.exec_cmd("wl-paste --type image --watch cliphist store # Stores only image data")
   hl.exec_cmd("mpv --no-video /home/vetula/.assets/audio/bootsound.opus")
   hl.exec_cmd("udiskie -A -n -t &")
   hl.exec_cmd("QS_NO_RELOAD_POPUP=1 QML_XHR_ALLOW_FILE_WRITE=1 QML_XHR_ALLOW_FILE_READ=1 quickshell")
   hl.exec_cmd(home .. ".scripts/setwallpaper.sh")
   hl.exec_cmd("gtk-launch fw-fanctrl-ui")
   hl.exec_cmd("Telegram -startintray")
   setTouchpadState()
   setTouchscreenState()
end)

hl.on("config.reloaded",function()
	hl.notification.create({ text = "Config reloaded", timeout = 2000, icon = "ok" })
	setTouchpadState()
	setTouchscreenState()
end)
