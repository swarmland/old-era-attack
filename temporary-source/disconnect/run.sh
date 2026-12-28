#!/bin/zsh
set -u
dir=.tmp/disconnect
pids=()
for role in server 1 2 4; do
 /Applications/Godot-4.7.2.app/Contents/MacOS/Godot --headless --script $dir/window.gd -- "$role" >$dir/window-$role.log 2>&1 &
 pids+=($!)
done
for i in {1..180}; do
 if grep -q Listening $dir/window-server.log; then touch $dir/available; break; fi
 sleep .5
done
for pid in "${pids[@]}"; do wait "$pid"; echo "Exited $?"; done
tail -n 8 $dir/window-*.log
