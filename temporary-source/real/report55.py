from pathlib import Path
from update_score import score
from data55 import *
s=score(Path('through53.md').read_text(),55,'Spreading fire and collision response',gem,cla,vals)
s=s[:s.index('Round 52 has')]+intro+"""

[Inspect the spell and fall](livefight.html) · [Before the cast](livefight56/windup.png) · [First contact](livefight56/burst.png) · [At 1.6 seconds](livefight56/fight.png)

"""+s[s.index('[Hear the new march]'):]
s=s.replace('pass52/battle.png)','pass55/battle.png)',1).replace('8 / 7 in round 52',ui+' in round 55').replace('through50.md','through53.md').replace('contacts52.log','contacts55.log').replace('contacts52.gd','contacts55.gd')
i=s.index('The main three-view and movement sets')
s=s[:i].rstrip()+"""
| Firelight · [Gemini](fightcheck54a.md) / [Claude](fightcheck54b.md) | 6 / 6 | 5 / 4 | 4 / 6 | 4 / 2 | 7 / 7 |
| Sidestep · [Gemini](fightcheck55a.md) / [Claude](fightcheck55b.md) | 5 / 6 | 4 / 5 | 5 / 5 | 4 / 2 | 6 / 6 |
| Interrupted step · [Gemini](fightcheck56a.md) / [Claude](fightcheck56b.md) | """+fight+""" |

The [first change](livefight54.log) gave allied strikes a thin timing edge. Enemy warnings retain danger hatching. The moving core and trailing envelope sample a changing density field along the line of sight. Fire borrows a light from the existing three-light pool at the highest detail. The [second change](livefight55.log) spreads ground damage over 0.27 seconds and varies the launch times of soil fragments. Nearby infantry sidestep a visible fallen mount. That offset affects only the rendered model. The [third change](livefight56.log) carries the loss of balance into the fall when a soldier goes down mid-step.

At 1.6 seconds, the infantry head height changed from [1.40 m](fallcheck55.log) to [0.74 m](fallcheck56.log). The fallen rider was at 0.25 m in both native replays. """+observation+"""

The eight-scene comparison is from round 55. The last change applies to the interrupted sidestep in the simulated fight. The earlier scripted crowd sequence is retained as a separate comparison. Each pair of review sessions received identical PNG files.

"""+s[s.index('The original web run'):]
s=s.replace('in round 53. The native',cleanup+' The native')
s=s.replace('2,048 checks','2,064 checks').replace('Graphics had 563','Graphics had 574').replace('motion 192','motion 197').replace('416 comparison','432 comparison').replace('eighteen frames of the simulated fight','45 frames of the simulated fight').replace('[gameplay run](pass52.log)','[gameplay run](pass55.log)')
Path('results.md').write_text(s)
