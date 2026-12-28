ulimit -f 4000000
set -eu
D=.tmp/pov
HOME="$PWD/.tmp" /Applications/Godot-4.7.2.app/Contents/MacOS/Godot --resolution 1152x720 --disable-vsync --fixed-fps "$((10/$4))" --write-movie "$D/$1.avi" --script $D/view.gd -- "$2" "$3" "$4" "$5" "${6:-0}" >"$D/$1.log" 2>&1
tail -6 "$D/$1.log"
