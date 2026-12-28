from pathlib import Path
from update_score import score
from data78 import *
s=score(Path('through76.md').read_text(),77,'Sampled hoof contact and softer flame overlap','5 / 5.5 / 6','5 / 6 / 5.5',['7 / 7','5 / 4','5 / 5','6 / 6','Unrated','7 / 7','7 / 3','7 / 7','8 / 7','7 / 7'])
s=score(s,78,'Fractured shelves and selection arcs',gem,cla,vals)
s=s[:s.index('In round 76 Gemini')]+intro+'''

## The visible hoof against the surface

[Compare the eight scenes](index.html) · [See the encounter timeline](command.html?trial=78) · [Three perspectives on one encounter](cross.html)

The prior test correctly located the four foot joints. It could miss a toe intersecting a raised rock. The new test also skins vertices bound to each foot and records the lowest clearance from the ground and visible rocks for 40 headings at six distances. It checks 960 stationary shoes with the game rig. It does not establish whether the moving gait is smooth or the shadows are convincing.

| Geometry and pose | Shoes buried over 5 cm | Worst penetration | Largest air gap |
|---|---:|---:|---:|
| [Previous](soles77.log) | 132 | 21.4 cm | 0.7 cm |
| [Six support samples per hoof](soles77b.log) | 34 | 17.5 cm | 2.1 cm |
| [First stone shelves](soles77c.log) | 25 | 15.4 cm | 2.0 cm |
| [Irregular plates and wider bevels](final79/motion.log) | 19 | 10.7 cm | 2.5 cm |

The [first shelves](pass77/battle.png) repeated the same six sides. The [next version](pass78/battle.png) varies the fracture direction, silhouette and soil cover. A shared mesh now uses 24,522 vertices instead of 26,820. The [camera check](final79/graphics.log) covers 3,564 points around the summit. The simulation and camera now follow the same ledges used by the poses. The radial collapse curve is unchanged. This elevation correction came after the staged shots, so the precise on-slope camera height can differ.

## Running encounters

Both reviewers checked [the earlier sequence](command.html?trial=77). [Gemini](fieldcheck77a.md) and [Claude](fieldcheck77b.md) gave grounding 6 / 5, hits 7 / 7, persistent marks 8 / 7 and orders 8 / 8. Gemini could not score footfalls and Claude gave them 2.

'''+encounter+'\n\n'+s[s.index('## What the shadows contributed'):]
s=s.replace('through75.md','through76.md').replace('8.5 / 7 in round 76.',ui+' in round 78.').replace('pass76.log','pass78.log').replace('688 comparison','720 comparison').replace('2,144 checks. Graphics had 598','2,150 checks. Graphics had 602').replace('motion 202,','motion 204,')
Path('results.md').write_text(s)
