#!/bin/bash
# PORTMASTER: Descent II - software renderer (dArkOS / RG353V)

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms2/ports/PortMaster"
fi

source $controlfolder/control.txt
[ -f "\( {controlfolder}/mod_ \){CFW_NAME}.txt" ] && source "\( {controlfolder}/mod_ \){CFW_NAME}.txt"

get_controls

GAMEDIR="/$directory/ports/descent2"
GAME="d2x-rebirth-volky.sw"
ASPECT_X=${ASPECT_X:-4}
ASPECT_Y=${ASPECT_Y:-3}

cd "$GAMEDIR" || exit 1
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1
rm -rf "$GAMEDIR/config/gamelog.txt"
$ESUDO chmod +x -R "$GAMEDIR"/*

bind_directories \~/.d2x-rebirth "$GAMEDIR/config"

export LD_LIBRARY_PATH="$GAMEDIR/libs:$LD_LIBRARY_PATH"
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
export SDL_FORCE_SOUNDFONTS=1
export SDL_SOUNDFONTS="$GAMEDIR/soundfont.sf2"

if [ -f "./d2x.ini" ]; then
  sed -i 's/^-gl_fixedfont/; -gl_fixedfont/' ./d2x.ini
fi

CHEATS=""
if [ -f "./cheats.txt" ]; then
  CHEATS=$(grep -v '^#' ./cheats.txt | grep '=1' | cut -d'=' -f1 | tr '\n' ' ')
fi
export TEXTINPUTPRESET="$CHEATS"

if [ -f "$GAMEDIR/config/descent.cfg" ]; then
  sed -i "s/^ResolutionX=.*/ResolutionX=$DISPLAY_WIDTH/" "$GAMEDIR/config/descent.cfg"
  sed -i "s/^ResolutionY=.*/ResolutionY=$DISPLAY_HEIGHT/" "$GAMEDIR/config/descent.cfg"
  sed -i "s/^AspectX=.*/AspectX=$ASPECT_Y/" "$GAMEDIR/config/descent.cfg"
  sed -i "s/^AspectY=.*/AspectY=$ASPECT_X/" "$GAMEDIR/config/descent.cfg"
fi

echo "Using software renderer binary"
$GPTOKEYB "$GAME" -c "config/joy.gptk" &
pm_platform_helper "$GAMEDIR/$GAME"
./"$GAME" -hogdir data -maxfps 60

pm_finish