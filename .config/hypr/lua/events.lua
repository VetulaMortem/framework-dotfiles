----------------
---- EVENTS ----
----------------
hl.on("keybinds.submap",function(name)
	if name == "" then
		hl.notification.create({ text = "Submap: reset",timeout = 2000,icon = "ok"})
	else
		hl.notification.create({ text = "Submap: " .. name .. " activated",timeout = 2000,icon = "ok"})
	end
end)
hl.on("screenshare.state",function(active,type,display)
     currentWindows = hl.get_active_workspace().windows
     if active then
	if currentWindows > 0 then
		--hl.exec_cmd("notify-send EVENTS 'now sharing " .. display .. "'")
		hl.exec_cmd("hyprctl hyprpaper wallpaper 'eDP-1, /home/vetula/.assets/wallpapers/wallhaven-6opprx.jpg'")
    	end
    else
	if currentWindows > 0 then
		--hl.exec_cmd("notify-send EVENTS 'stopped sharing " .. display .. "'")
		hl.exec_cmd("hyprctl hyprpaper wallpaper 'eDP-1, /home/vetula/.assets/eDP-1'")
	end
    end
end)
hl.on("window.open",function(window)
		--hl.notification.create({ text = "Window Opened:" .. window.class, timeout = 2000, icon = "ok" })
		if window.class and window.class:match("^steam_app") then
			runGameModeScript("gaming")
		end
end)
hl.on("window.close",function(window)
		--hl.notification.create({ text = "Window Closed:".. window.class, timeout = 2000, icon = "ok" })
		if window.class and window.class:match("^steam_app") then
			runGameModeScript("battery")
		end
end)
