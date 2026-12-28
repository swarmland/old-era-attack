from pathlib import Path
from update_score import score
from data61 import *
s=score(Path('through56.md').read_text(),61,'Close framing, ash floor and grass response',gem,cla,vals)
s=s[:s.index('Round 55 has')]+intro+'\n\n'+s[s.index('[Inspect the spell and fall]'):]
s=s.replace('livefight56/','livefight61/').replace('pass55/battle.png)','pass61/battle.png)',1).replace('8 / 7.5 in round 55',ui+' in round 61').replace('through53.md','through56.md').replace('contacts55.','contacts60.')
i=s.index('\n',s.index('(fightcheck56b.md)'))
s=s[:i]+'''
| Recessed earth · [Gemini](fightcheck58a.md) / [Claude](fightcheck58b.md) | 6 / 6 | 5 / 5 | 5 / 6 | 6 / 2 | 7 / 7 |
| Ground cover · [Gemini](fightcheck60a.md) / [Claude](fightcheck60b.md) | 6 / 6 | 4 / 4 | 5 / 5 | 3 / 2 | 6 / 6 |
| Diving cast · [Gemini](fightcheck61a.md) / [Claude](fightcheck61b.md) | '''+fight+' |'+s[i:]
i=s.index('The eight-scene comparison')
s=s[:i]+'''The [first soil pass](livefight58/end.png) added a recessed floor and compressed the rim under a fallen mount. The [next pass](livefight60/end.png) moved five ground materials onto the same impact and footprint data. Stalks cleared the hole, but both reviewers scored persistent marks lower. The new [ash floor](livefight61/end.png) has more reflected light and displaced material under the flank.

At short range, the [incoming fireball](livefight60/windup.png) overlapped the target's head. A separate attack streak appeared around the time the spell landed. The [revised flight](livefight61/windup.png) accelerates into the same hit tick. Close follow uses a 44° field of view and raises the look point by up to 61 cm. The offset eases away during remote inspection. '''+observation+'''

'''+s[s.index('The original web run'):]
s=s.replace('rounds 53 through 56','rounds 53 through 56, 58 and 60'+cleanup)
i=s.index('\n',s.index('(ridecheck44b.md)'))
s=s[:i]+'''
| Level control · [Gemini](flatcheck59a.md) / [Claude](flatcheck59b.md) | 5 / 5 | 6 / 6 | 5 / 4 |
| Full effect · [Gemini](ridecheck60a.md) / [Claude](ridecheck60b.md) | '''+ride+''' |

The [level control](flat.gd) removes the orange effect after damage, retaining the same fall. Compare [level ground](rider59/ending.png) with the [full effect](rider60/ending.png). These captures precede the change to flight timing and the final ash shader. The separate simulated encounter at 3.95 seconds measured a change in minimum skinned vertex height from [59.4 mm](measure56.log) to [7.6 mm](measure60.log) above the original plane. This checks one pose. It cannot establish contact over the whole body or on irregular terrain.
'''+s[i:]
s=s.replace('2,064 checks','2,074 checks').replace('Graphics had 574','Graphics had 584').replace('432 comparison','448 comparison').replace('54 mounted','72 mounted').replace('45 frames of the simulated','72 frames of the simulated')
Path('results.md').write_text(s)
