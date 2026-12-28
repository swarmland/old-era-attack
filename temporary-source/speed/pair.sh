set -e
for version in original updated; do
 script=benchmark.gd
 if [ "$version" = original ]; then script=.tmp/speed/benchmark.gd; fi
 /Applications/Godot-4.7.2.app/Contents/MacOS/Godot --windowed --resolution 1152x720 --fixed-fps 60 --quit-after 380 --script "$script" -- ultra storm pan capture >.tmp/speed/${version}pan-ultra.log 2>&1
 cp .tmp/bench/Ultra-3.png .tmp/speed/${version}pan.png
 tail -8 .tmp/speed/${version}pan-ultra.log
done
