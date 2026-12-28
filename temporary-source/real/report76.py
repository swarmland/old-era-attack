from pathlib import Path
from update_score import score
from data76 import *
s=score(Path('through75.md').read_text(),76,'First-person framing and contact shadows',gem,cla,vals)
s=s[:s.index('In round 75 both reviewers')]+intro+'''

## What the shadows contributed

[Compare all three views](index.html) · [New command encounter](command.html?trial=76) · [Gemini](fieldcheck76a.md) · [Claude](fieldcheck76b.md)

The [diagnostic run](ground76.log) held shader time and the camera fixed using the round 75 summit geometry. Each capture waited for three rendered frames after switching effects. Starting with [both effects](ground76/original.png), I hid [the 48 contact patches](ground76/no_contacts.png), disabled [both layers](ground76/no_ao_contacts.png), then restored [contact alone](ground76/no_ao.png) and finally [both](ground76/restored.png).

The [measurement](light76.txt) uses the mean RGB value on a 0–255 scale for a lower slope rectangle, x 370–809 and y 415–624. Removing contact patches raised the mean by 7.39. Removing screen space occlusion raised it by 3.25. Restoring both reproduced the starting frame. [Measurement code](light76.py) · [Scene script](ground76.gd)

The [revised slope](pass76/battle.png) has lighter body shadows and narrower hoof shadows. The physical stance is unchanged. The [first-person camera](pass76/first.png) leaves more room to see the path when the hands are at rest. Command view uses projected pixel size to enlarge loose soil and dust around foot contacts, with a world size limit.

'''+encounter+'\n\n'+s[s.index('## What changed in rounds 73'):]
s=s.replace('through72.md','through75.md').replace('8 / 8 in round 75.',ui+' in round 76.').replace('pass75.log','pass76.log').replace('672 comparison','688 comparison')
Path('results.md').write_text(s)
