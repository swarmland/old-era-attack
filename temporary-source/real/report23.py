from pathlib import Path
import re
s=Path('through21.md').read_text()
s=s[:s.index("## All ten objectives")].rstrip()+"""
| Overhead shadow projection and directional reactions | [4.5 / 5 / 5.5](p22a.md) | [5 / 5 / 5](p22b.md) |
| Recovery step, soil pressure and smoke | [POV](p23a.md) | [5 / 5.5 / 4.5](p23b.md) |

## All ten objectives

Each pair lists Gemini first and Claude second. Tactical UI readability in round 23 scored UI_SCORE / 7. The separate movement reviews below show how a wider time window affects judgments of the same encounter. See [round 21](through21.md) for prior results.

| Objective | Round 21 | Round 22 | Round 23 | Remaining issue |
| --- | --- | --- | --- | --- |
| Camera and perspective | 6 / 6 | 6.5 / 7 | A1 / 7 | Large foreground model |
| Weight and grounding | 5 / 5 | 5 / 5 | A2 / 5 | Rigid ranks and weak contact on slopes |
| Hit feedback | 5 / 5 | 6.5 / 5 | A3 / 6 | Recovery hidden by turning units |
| Terrain and water | 6 / 5.5 | 5.5 / 6 | A4 / 5 | Rock on the summit still looks stretched |
| Spatial audio and footfalls | Unrated | Unrated | Unrated | See movement and stereo checks |
| Construction | 7 / 7 | 6 / 6 | A6 / 7 | Limited visible activity |
| Impact marks | 6 / 4.5 | 6 / 4 | A7 / 6 | Surface reads flat at a distance |
| Atmosphere and lighting | 7 / 6 | 6.5 / 7 | A8 / 7 | Murky green overhead tint |
| Commands | 8 / 7 | 8 / 7 | A9 / 7 | Stacked markers obscure the formation |
| Match ending | 6 / 7.5 | 6.5 / 8 | A10 / 8 | Limited celebration in the world |

"""+s[s.index("## Independent sequence checks"):]
s=s[:s.index("Both reviewers saw")].rstrip()+"""
| Directional shadows and first reaction · [Gemini](walkcheck22a.md) / [Claude](walkcheck22b.md) | 5 / 6 | 3 / 4 | 4 / 3 | 5 / 6 |
| Recovery step, smoke and ground pressure · [Gemini](walkcheck23a.md) / [Claude](walkcheck23b.md) | 5 / 5 | 3 / 6 | 4 / 3 | 6 / 6 |

Both reviewers recognized the cast shadows and scuffs. Both still had trouble reading the physical response to the blast. The hits coincide with a turn and the next movement order. Overlap in the staged formation makes it difficult to see the moment when a hoof or boot touches the ground.

## What the physical tests establish

In a [controlled render](shadow22.log), [the earlier projection](shadow22/before.png) showed almost no long unit shadows. A [tighter projection](shadow22/tuned.png) restored them. The camera now uses a 112 m far plane in command mode and 192 m in both perspective views. A [wide render](lod23/orders.png) confirmed the [batched models](lod23.log) also cast shadows.

A [native replay](probe23.log) measured the head and root of each unit. At the 0.24 s sample, one infantry root had moved 0.35 m farther outward than in the [earlier replay](probe22.log). The renderer removes the temporary displacement before the next interpolation. Tests exercise recovery after turning, switching detail and returning to rest. These measurements establish motion in the rig. Both reviews still found it difficult to see in the frames.

"""+s[s.index("## How to interpret"):]
s=s.replace('shows four runs','shows six runs').replace('walk21.log','walk23.log').replace('pass21.log','pass23.log').replace('52 visible tracks on Ultra','52 simultaneous footprint effects on Ultra. A separate history retains up to 192 depressions for 11 seconds')
s=s.replace('The independent scores refer to the earlier wording.', 'The round 21 scores refer to the earlier wording. Rounds 22 and 23 show the updated panel.')
s=s.replace('Eight native Godot headless suites passed 1,103 checks. Graphics had 502, motion 157','Nine native Godot headless suites passed 1,398 checks. Graphics had 523, motion 164').replace('sound 57 and map 164','sound 57, map 164 and champion 267')
s=s[:s.index('One intermediate graphics run')]+'''Intermittent graphics-test runs reported 12 leaked objects at shutdown. The final two runs did not reproduce the warning. The cause is unresolved. Gallery checks decoded 240 image instances and stepped through 54 distinct movement frames. The latest review copies matched the original captures byte for byte.

'''+s[s.index('The [stereo capture]'):]
s=s.replace('bench21.log','bench23.log').replace('averaged 2.42, 2.12 and 4.64','averaged 2.26, 1.74 and 3.69')
for url in re.findall(r'\]\(([^)]+)\)',s): assert Path(url).is_file(),url
Path('draft23.md').write_text(s)
