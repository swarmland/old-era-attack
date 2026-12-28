set -eu
export HOME="$PWD/.tmp"
for test in old1 new1 new2 old2; do
  case $test in old*) file=".tmp/visual4/original/benchmark.gd";; new*) file=benchmark.gd;; esac
  log=.tmp/visual4/$test.log
  /Applications/Godot-4.7.2.app/Contents/MacOS/Godot --audio-driver Dummy --resolution 1280x720 --script "$file" -- ultra storm > "$log" 2>&1
  grep -E 'frame mean|Median draws' "$log"
  if grep -q 'ERROR' "$log"; then exit 2; fi
done
