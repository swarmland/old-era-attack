# The Roads of the Vale

An original score for Old Era Attack. All five themes and both combat parts share 48 bars of 6/8 in D minor. At 60 dotted quarters per minute each loop takes 96 seconds. Each theme has a statement, a contrasting middle and a return. The harp and reed lines carry the tune across the map.

| Part | Where it plays | Sound |
| --- | --- | --- |
| Crown | Menu and both capital islands | Horn, oboe and strings |
| Sea | Bridges and open water | Clarinet, flute and rocking cello |
| Isles | Westwatch, Northreach and Eldergold | Pizzicato strings, harp and bells |
| Vale | Mainland | Oboe passing the melody to clarinet and flute |
| Den | Within 40 m of Veyra | Bassoon, choir and timpani |
| Pursuit | Nearby skirmishes | Bowed ostinato, horns and timpani |
| Siege | Sustained or intense fighting | Brass, drums, high strings and choir |

The score follows the hero, or the camera for the King and eagle view. Staying in a region for about 0.7 seconds starts a crossfade. The client samples visible hits within 32 m ten times per game second. Repeated damage raises the intensity and a lull lets the percussion recede. Each new part enters at the current musical position. Inactive parts stop decoding.

Use `godot --headless --script test_score.gd` to check loops, transitions, timing, visibility and mute behavior.

## Rebuild on macOS

Players only need the bundled Ogg files. The offline render uses Swift, AVFoundation, the built-in General MIDI bank, Python 3.10+, NumPy and SoundFile 0.13 or later. Run from the project root.

```sh
python3 music/compose.py
swiftc music/render.swift -o .tmp/score/render
.tmp/score/render crown sea isles vale den pursuit siege
python3 music/master.py
```

The master folds instrument tails back into the first bar and applies a circular stereo hall response. It also writes a listening mix to `.tmp/score/roads.wav`. The mix visits the castle, crossing, islands, mainland and den in 16-second sections. Pursuit enters at 0:54 and Siege at 1:12 before the closing castle reprise.
