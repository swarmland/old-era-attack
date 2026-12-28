HOME="$PWD/.tmp" /Applications/Godot-4.7.2.app/Contents/MacOS/Godot --disable-vsync --resolution 1280x800 --script .tmp/lumen/test.gd -- "$1" >.tmp/lumen/$1.log 2>&1
tail -10 .tmp/lumen/$1.log
