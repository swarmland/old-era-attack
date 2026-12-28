export HOME="$PWD/.tmp"
for i in 6 7 8 9 10 11; do
 /Applications/Godot-4.7.2.app/Contents/MacOS/Godot --headless --script balance.gd -- "$i" > ".tmp/pressure/$1$i.log" 2>&1 &
done
wait
grep -h '^RESULT' .tmp/pressure/"$1"*.log|wc -l
