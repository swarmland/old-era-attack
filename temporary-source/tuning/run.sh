export HOME="$PWD/.tmp"
for i in 0 2 3; do
 /Applications/Godot-4.7.2.app/Contents/MacOS/Godot --headless --script balance.gd -- "$i" > ".tmp/tuning/$1$i.log" 2>&1 &
done
wait
grep '^RESULT' .tmp/tuning/"$1"*.log
