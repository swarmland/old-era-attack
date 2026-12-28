export HOME="$PWD/.tmp"
for i in 1 4 5; do
 /Applications/Godot-4.7.2.app/Contents/MacOS/Godot --headless --script balance.gd -- "$i" > ".tmp/food/$1$i.log" 2>&1 &
done
wait
grep '^RESULT' .tmp/food/"$1"*.log
