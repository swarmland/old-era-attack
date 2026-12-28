set -eu
for j in 0 1 2 3 4 5; do
 (
 python3 .tmp/pov/render.py "$j" >".tmp/pov/encoder$j.log" 2>&1
 if [ "$j" -gt 3 ]; then
  role=$((j+2))
  python3 .tmp/pov/render.py "$role" >".tmp/pov/encoder$role.log" 2>&1
 fi
 ) &
done
wait
