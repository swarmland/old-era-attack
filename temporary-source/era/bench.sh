set -e
for run in 1 2 3; do
 for mode in fixed pan; do
  for level in ultra potato; do
   /Applications/Godot-4.7.2.app/Contents/MacOS/Godot --windowed --position 3200,1200 --resolution 1440x900 --audio-driver Dummy --fixed-fps 60 --script benchmark.gd -- "$level" review storm "$mode" > ".tmp/era/$1/$mode-$level-$run.log" 2>&1
  done
 done
done
for level in ultra potato; do
 /Applications/Godot-4.7.2.app/Contents/MacOS/Godot --windowed --position 3200,1200 --resolution 1440x900 --audio-driver Dummy --fixed-fps 60 --script benchmark.gd -- "$level" review storm pan muster > ".tmp/era/$1/muster-$level.log" 2>&1
done
