set -e
base="$PWD"
work=.tmp/score/rebuild
mkdir -p "$work/.tmp/score" "$work/music"
cp music/*.py "$work/music"
cp .tmp/score/{crown,den,isles,vale,sea,pursuit,siege,stillwater}.caf "$work/.tmp/score"
cd "$work"
export PYTHONPATH="$base/.tmp/score/deps"
python3 music/compose.py
python3 music/master.py
python3 - "$base" <<'PY'
import numpy as np, soundfile as sf, sys
from pathlib import Path
for f in Path("music").glob("*.ogg"):
 x,_=sf.read(f,dtype='float32')
 y,_=sf.read(Path(sys.argv[1])/f,dtype='float32')
 print(f,abs(x-y).max())
 assert np.array_equal(x,y)
PY
