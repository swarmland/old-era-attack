from report38 import extend
from pathlib import Path
p=Path('results.md')
s=p.read_text().replace('(p35b.md) |','(p35b.md) |\n| Hero scale and health bars | [5 / 6.5 / 6](p39a.md) | [5 / 5.5 / 5](p39b.md) |')
a=s.index('| Objective |');b=s.index('## Endings under')
s=s[:a]+extend(s[a:b].strip().splitlines(),['Round 39','---','7 / 6','5 / 6','5 / 6','6.5 / 6','Unrated','6 / 7','5.5 / 5.5','7.5 / 7','8 / 7','6.5 / 8'])+s[b:]
s=s.replace('uses round 35','uses round 39').replace('readability scored 8 / 7.', 'readability scored 8 / 7.5 in round 39.').replace('the absence of physical rubble','the scale of the rubble').replace('288 comparison','304 comparison').replace('](rider.gd)',' ](rider38.gd)').replace('fixture ]','fixture]').replace('## What changed in the game','''## What changed in the game

- The hero scale multiplier dropped from 1.43 to 1.10. Hero selection height follows the rendered model, and HUD badges sit closer to the head. Ordinary infantry and cavalry use compact health bars at command distance. Claude still saw overlap and found the hero small in the follow view.''')
p.write_text(s)
