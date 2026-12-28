## Hillside trials

[Compare all three views](bank.html) · [Input and test checks](verified268.log) · [Native motion](final268/motion.log) · [Graphics](final268/graphics.log)

Round 262 is the baseline. Each build uses 16 fixed simulation positions on two parts of a raised hill, then a scripted 0.72 second march. The close rigs adjust stance within the formation. The gallery includes all nine views. The blind comparisons cover the crest in all three views, the bank in hero view and the march in first person and hero view. Each reviewer also scored the same eight broader scenes. Clouds, foliage, pose timing and the judgement of unchanged scenes vary.

| Trial | New build | Slope comparisons | Eight broader scenes |
|---|---|---|---|
| 263 | B | [Gemini](slopeAB263a.md) · [Claude](slopeAB263b.md) | [Gemini](p263a.md) · [Claude](p263b.md) |
| 264 | A | [Gemini](slopeAB264a.md) · [Claude](slopeAB264b.md) | [Gemini](p264a.md) · [Claude](p264b.md) |
| 266 | B | [Gemini](slopeAB266a.md) · [Claude](slopeAB266b.md) | [Gemini](p266a.md) · [Claude](p266b.md) |
| 267 | A | [Gemini](slopeAB267a.md) · [Claude](slopeAB267b.md) | [Gemini](p267a.md) · [Claude](p267b.md) |
| 268 | B | [Gemini](slopeAB268a.md) · [Claude](slopeAB268b.md) | [Gemini](p268a.md) · [Claude](p268b.md) |

**263** added smaller rock features, more uneven grass and staggered footing. Both reviewers preferred the first-person march, though Gemini flagged crowding in the static shot. The placement initially contributed false strides when the ground moved.

**264** separated the stance from movement, adjusted uphill pitch and deepened command shadows. Gemini preferred the baseline in five pairs. Claude preferred its moss and reported painted shadows. The next trial removed the darker command shading.

**266** introduced individual shield positions and armour finishes. Reject this trial for mounted balance. Two checks failed in the [motion log](final266/motion.log). A preceding script naming conflict in 265 was fixed before generating any visual evidence.

**267** restricted the extra torso movement to infantry. Claude preferred the earlier horse pitch on both the crest and bank.

**268** restores the original pitch, reduces side-to-side shifts on the hill, extends contact shading along the boot and lowers the walking sole slightly. Placement leaves the simulation, pathfinding and targeting unchanged.

## Formation motion and sound

[First trial](hillstride263.log) · [Latest trial](hillstride268.log) · [March probe before](ridgegap267.log) · [March probe after](ridgegap268.log) · [Headless stereo](march266.wav) · [Levels](audio266.log)

Raising and expiring the hill originally triggered three and one unintended foot contacts respectively in each view. All three roles now register zero during both transitions and while stationary. Marching still triggers both troop and horse sounds. The separate native sound-bank capture in 266 measured about 5.1 dB of channel separation and a 14.37 dB decrease in hoof volume from 3 to 12 metres. The sound bank is unchanged.

The first-person march probe compares the lowest weighted boot vertex with the supporting surface for eight infantry over 18 ticks. Maximum clearance fell from 16 mm to 0.5 mm. This tradeoff increased the deepest penetration from 33 to 41 mm and mean absolute error from 5.3 to 9.5 mm. A close numerical fit cannot establish that the foot reads as grounded in silhouette. The WebGL captures used muted dummy audio and logged unsupported sample playback and shutdown allocator warnings. Native runs logged a macOS certificate warning.
