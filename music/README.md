# The Roads of the Vale

An original score for Old Era Attack. Eight stereo parts share 96 bars of 6/8. At 60 dotted quarters per minute, one pass takes **3 minutes 12 seconds**. The opening lute call returns on the horn. Halfway through, the second movement, *Lanterns*, opens in D Dorian, travels through F major and returns to D minor.

| Part | Where it plays | Sound |
| --- | --- | --- |
| Crown | Menu and both capital islands | Paired lute strings, answering horn, choir |
| Sea | Bridges and open water | Mellow reed, rocking harp and cello |
| Isles | Westwatch, Northreach and Eldergold | Psaltery, pizzicato strings and hand percussion |
| Vale | Mainland | Whistle ornaments, lute and strings |
| Den | Within 40 m of Veyra | Low cello, choir, horn and timpani |
| Stillwater | Long peaceful stays outside the den | Bell, open fifths and short, widely spaced phrases |
| Pursuit | Nearby skirmishes | Bowed and picked strings, frame drum and low horn |
| Siege | Intense fighting | Alternating hand drums, brass calls, high strings and choir |

The score follows the hero, or the camera for the King and eagle view. Staying in a new region for about 0.7 seconds starts an equal-power crossfade. Each new part joins the current musical position. Inactive parts stop decoding.

After 112 peaceful seconds in one region, the music settles into Stillwater for 48 seconds. This cycle is 32 seconds shorter than the score, so different passages surface on successive stays. Moving into a new region or building combat pressure brings the local theme back. The client samples visible hits within 32 m ten times per game second. Repeated damage brings in Pursuit and then Siege. A lull lets both recede.

Use `godot --headless --script tests/test_score.gd` to check timing, region changes, interludes, combat visibility, loop boundaries and mute behavior.

## Rebuild on macOS

Players only need the bundled Ogg files. The offline render uses Swift, AVFoundation, the built-in General MIDI bank, Python 3.10+, NumPy and SoundFile 0.13 or later. Run from the project root.

```sh
python3 music/compose.py
swiftc music/render.swift -o .tmp/score/render
.tmp/score/render crown sea isles vale den stillwater pursuit siege
python3 music/master.py
```

- `compose.py` writes the orchestral notes and synthesized performances to `.tmp/score/`. Each six-character melody cell spans a bar. A dash extends a note and a period marks a rest. Lowercase starts at C4, uppercase at C5. Use `h` for B flat, `n` for B natural, `x` for C sharp and `s l j k` for G3, A3, B flat 3 and B3.
- `render.swift` renders the orchestral parts with five seconds of release time.
- `instruments.py` synthesizes the lute, psaltery, whistle, reed, bell, drums and seed shaker from oscillators and seeded noise. No additional samples are needed.
- `master.py` combines the performances, folds releases into the first bar and applies a circular stereo hall response. Each decoded loop must contain 8,467,200 stereo frames at 44.1 kHz.

The master also writes a listening mix to `.tmp/score/roads.wav`. This short tour brings in Pursuit at 0:54, Siege at 1:12 and a Stillwater excerpt at 2:08 before the return to the den and castle.
