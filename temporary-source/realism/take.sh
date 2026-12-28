set -eu
ulimit -f 500000
HOME="$PWD/.tmp" /Applications/Godot-4.7.2.app/Contents/MacOS/Godot --disable-vsync --resolution 1440x900 --fixed-fps 30 --quit-after 550 --write-movie ".tmp/realism/$1.avi" --script .tmp/realism/take.gd >".tmp/realism/$1.log" 2>&1
tail -10 ".tmp/realism/$1.log"
