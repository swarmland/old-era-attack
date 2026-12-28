## Hillside trials

[Compare all three views](bank.html) · [Input and test checks](verified269.log) · [Native motion](final269/motion.log) · [Graphics](final269/graphics.log)

Round 262 is the baseline. Each build uses 16 fixed simulation positions on two parts of a raised hill, then a scripted 0.72 second march. The close rigs adjust stance within the formation. The gallery includes all nine views. The blind comparisons cover the crest in all three views, the bank in hero view and the march in first person and hero view. Each reviewer also scored the same eight broader scenes. Clouds, foliage, pose timing and the judgement of unchanged scenes vary.

| Trial | New build | Slope comparisons | Eight broader scenes |
|---|---|---|---|
| 263 | B | [Gemini](slopeAB263a.md) · [Claude](slopeAB263b.md) | [Gemini](p263a.md) · [Claude](p263b.md) |
| 264 | A | [Gemini](slopeAB264a.md) · [Claude](slopeAB264b.md) | [Gemini](p264a.md) · [Claude](p264b.md) |
| 266 | B | [Gemini](slopeAB266a.md) · [Claude](slopeAB266b.md) | [Gemini](p266a.md) · [Claude](p266b.md) |
| 267 | A | [Gemini](slopeAB267a.md) · [Claude](slopeAB267b.md) | [Gemini](p267a.md) · [Claude](p267b.md) |
| 268 | B | [Gemini](slopeAB268a.md) · [Claude](slopeAB268b.md) | [Gemini](p268a.md) · [Claude](p268b.md) |
| 269 | A | [Gemini](slopeAB269a.md) · [Claude](slopeAB269b.md) | [Gemini](p269a.md) · [Claude](p269b.md) |

**263** added smaller rock features, more uneven grass and staggered footing. Both reviewers preferred the first-person march, though Gemini flagged crowding in the static shot. The placement initially contributed false strides when the ground moved.

**264** separated the stance from movement, adjusted uphill pitch and deepened command shadows. Gemini preferred the baseline in five pairs. Claude preferred its moss and reported painted shadows. The next trial removed the darker command shading.

**266** introduced individual shield positions and armour finishes. Reject this trial for mounted balance. Two checks failed in the [motion log](final266/motion.log). A preceding script naming conflict in 265 was fixed before generating any visual evidence.

**267** restricted the extra torso movement to infantry. Claude preferred the earlier horse pitch on both the crest and bank.

**268** restores the original pitch, reduces side-to-side shifts on the hill, extends contact shading along the boot and lowers the walking sole slightly. Placement leaves the simulation, pathfinding and targeting unchanged.

**269** uses a smaller downward adjustment. The planted ankle rolls toward the support plane, and the loaded knee flexes while the swing foot remains free. The change is confined to walking on raised terrain.

Both reviewers preferred 269 to 262 in the first-person march. Gemini scored weight and contact 7 versus 3, Claude 6.5 versus 6. Both preferred the original stationary first-person crest. Gemini cited horse roll and Claude cited grass obscuring boots. Gemini favoured 269 in the hero march and 262 on the hero crest. Both tied the overhead crest and hero bank. Broad grounding changed from 5 and 5 to 4 and 5.5. This is a walking improvement with unresolved static placement and posture.

## Formation motion and sound

[First trial](hillstride263.log) · [Latest trial](hillstride269.log) · [First probe](ridgegap267.log) · [Lowered boots](ridgegap268.log) · [Ankle and knee adjustment](ridgegap269.log) · [Headless stereo](march266.wav) · [Levels](audio266.log)

Raising and expiring the hill originally triggered three and one unintended foot contacts respectively in each view. All three roles now register zero during both transitions and while stationary. Marching still triggers both troop and horse sounds. The separate native sound-bank capture in 266 measured about 5.1 dB of channel separation and a 14.37 dB decrease in hoof volume from 3 to 12 metres. The sound bank is unchanged.

The first-person march probe compares the lowest weighted boot vertex with the supporting surface for eight infantry over 18 ticks. Distances are in millimetres. The 144 samples use the game's terrain support queries, including stone fragments. They measure the boot mesh against the ground, independently of the rig's stored contact points.

| Trial | Mean absolute error | Largest gap | Deepest penetration |
|---|---:|---:|---:|
| 267 | 5.3 | 16.0 | 33.1 |
| 268 | 9.5 | 0.5 | 40.9 |
| 269 | 4.3 | 18.7 | 34.5 |

The 269 build had the lowest average error and the largest single gap. A close numerical fit cannot establish that the foot reads as grounded in silhouette. The WebGL captures used muted dummy audio and logged unsupported sample playback and shutdown allocator warnings. Native runs logged a macOS certificate warning.
