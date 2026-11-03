#!/bin/bash
currentwallpaper=$(realpath $HOME/.assets/eDP-1 | xargs -I% basename)
if [ -n "$1" ];then
	themename=$1
else
        themename=${currentwallpaper%.*}
	themename=$(echo $themename | sed 's/wallhaven-//g')
fi
echo $themename
QUICKSHELL_DIR="$HOME/.config/quickshell"
OVERRIDES_FILE="$QUICKSHELL_DIR/overrides.json"


echo "Speichere als manuelles Theme..."
cp -v "$QUICKSHELL_DIR/ThemeColors.qml" $HOME/.assets/quickshell_themes/$themename.qml
cp -v $HOME/.config/kitty/theme.conf $HOME/.assets/kitty_themes/$themename.conf
cp -v $HOME/.config/cava/themes/framework $HOME/.assets/cava_themes/$themename
cp -v $HOME/.config/nvim/lua/theme/framework.lua $HOME/.assets/nvim_themes/$themename.lua
cp -v $HOME/.config/hypr/lua/colorTheme.lua $HOME/.assets/hypr_themes/$themename.lua

jq --arg key "$(realpath $HOME/.assets/eDP-1)" --arg val "$HOME/.assets/quickshell_themes/$themename.qml" '.[$key] = $val' $OVERRIDES_FILE > config.tmp.json && mv config.tmp.json $OVERRIDES_FILE
