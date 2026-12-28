set -eu
for j in 0 1 2 3; do
 (
  while ! grep -q "verified r$j-05" .tmp/pov/encoder$j.log; do sleep 4; done
  python3 .tmp/pov/render.py "$((6+j%2))" "$((2+2*(j/2)))" >".tmp/pov/extra$j.log" 2>&1
 ) &
done
wait
