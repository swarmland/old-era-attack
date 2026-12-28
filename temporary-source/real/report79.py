from pathlib import Path
from update_score import score
from data79 import *
s=score(Path('through78.md').read_text(),79,'Shared elevation and clean rematches',gem,cla,vals)
s=s[:s.index('Round 78 still falls short.')]+intro+'''

## The same encounter from three roles

[Switch perspectives](cross.html) · [Gemini](crosscheck79a.md) · [Claude](crosscheck79b.md) · [Setup](cross78.gd) · [Capture log](crossview79.log)

Each run uses the same opening positions and starts with the same squad order and spell. The player slot changes, so bots and damage can diverge. The frames show casting at 0.55 s, impact at 0.75 s and the aftermath at 2.45 s. The first two runs hide the HUD for inspection. These are discrete frames and cannot establish motion quality. Reviewers saw the nine originals, with no scores or threshold provided.

'''+cross+'''

The [initial trial](crossview78.log) revealed stale marks and was excluded from scoring. When the game returned directly to play between frames, two roles inherited scorch marks from a previous match. Reset now clears the effect history, light sources and GPU instance counts immediately. The [regression test](final79/graphics.log) checks this before a menu render. All three new runs show zero marks before the spell and one after. The WebGL encounter recorded all nine frames before logging a worker allocation error at shutdown.

'''+s[s.index('## The visible hoof against the surface'):]
s=s.replace('through76.md','through78.md').replace('8.5 / 7 in round 78.',ui+' in round 79.').replace('pass78.log','pass79.log').replace('720 comparison','736 comparison').replace('This elevation correction came after the staged shots, so the precise on-slope camera height can differ.', 'The correction arrived after round 78. [Round 79](pass79/battle.png) includes the aligned follow camera.')
Path('results.md').write_text(s)
