set -e
PYTHONPATH=music:.tmp/score/deps python3 -c 'from master import preview; preview()'
ffmpeg -loglevel error -y -i .tmp/score/roads.wav -codec:a libmp3lame -q:a 1 -metadata title="The Roads of the Vale" -metadata album="Old Era Attack" recordings/music/The-Roads-of-the-Vale.mp3
ffmpeg -hide_banner -nostats -i recordings/music/The-Roads-of-the-Vale.mp3 -af ebur128=peak=true -f null - 2>&1 | tail -14
