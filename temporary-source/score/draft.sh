set -e
export PYTHONPATH=music:.tmp/score/deps
for track in "$@"; do
  python3 -c "from master import master; master('$track')"
done
