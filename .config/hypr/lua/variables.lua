-------------------
---- VARIABLES ----
-------------------
require("lua.colorTheme")
home = "/home/vetula/"
mainMod = "SUPER"
terminal = "kitty"
fileManager = "thunar"
sizedWofi = "wofi --width 850 --height 450"
menu = sizedWofi .. " --show drun -I --insensitive"
runmenu = sizedWofi .. " --show run -I --insensitive"
mousestate = true
touchpadStatusFile = home .. ".config/hypr/mousepad.off"
touchstate = true
touchscreentatusFile = home .. ".config/hypr/touchscreen.off"

function runGameModeScript(mode)
    local script_path = home .. ".scripts/toggleGameMode.sh"
    -- Befehl zusammenbauen (z. B. /home/vetula/.scripts/toggleGameMode.sh Gaming)
    local command = script_path .. " " .. mode
    -- Skript im Hintergrund ausführen
    hl.exec_cmd(command)
end
function setTouchpadState()
	local file = io.open(touchpadStatusFile,"r")
	if file then
		file:close()
		mousestate=false
	else
		mousestate=true
	end
	hl.device({
		name = "pixa3854:00-093a:0274-touchpad",
		enabled = mousestate,
	})
end

function setTouchscreenState()
	local file = io.open(touchscreentatusFile,"r")
	if file then
		file:close()
		touchstate=false
	else
		touchstate=true
	end
	hl.device({
		name = "csw1322:00-3558:14fd",
		enabled = touchstate,
		transform = 0,
	})
end
