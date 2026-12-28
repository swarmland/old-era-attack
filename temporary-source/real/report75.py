from pathlib import Path
from update_score import score
from data75 import *
s=score(Path('through72.md').read_text(),73,'Forked leaf clusters','5 / 6.5 / 7','5 / 6 / 5',['7 / 7','5.5 / 4','5 / 5','7 / 6','Unrated','8 / 7','6.5 / 5','7.5 / 7','7.5 / 7','8 / 7'])
s=score(s,74,'Worn bridge approaches · exceeded gravel budget','4.5 / 6 / 6','5.5 / 6.5 / 6',['6.5 / 7','5 / 4','5.5 / 6','6.5 / 6','Unrated','7.5 / 7','6 / 6','6.5 / 7','7.5 / 8','7.5 / 8'])
s=score(s,75,'Ember seams, smoke and hit glints',gem,cla,vals)
s=s[:s.index('Round 72 has')]+intro+'''

## What changed in rounds 73 to 75

[Compare the three perspectives](index.html) · [See all nine command frames](command.html?trial=75) · [Gemini on the encounter](fieldcheck75a.md) · [Claude on the encounter](fieldcheck75b.md)

The [older tree](pass72/first.png) used a single broad spray per twig. The [new version](pass75/first.png) gives the four close deciduous meshes two smaller shoots at different angles. Distant meshes retain their original triangle count. Indexing lets the two triangles of each shoot reuse vertices. This adds detail to nearby crowns, with more geometry to draw in close views.

The road material originally transitioned 1.68 m inside the bridge. [The worn final course](pass75/hero.png) now slopes down from the deck to the cobbles. The [first gravel pass](final74/graphics.log) exceeded the 108,000 vertex budget. The [revised mesh](final75/graphics.log) uses 107,352 vertices for gravel and approaches.

[On impact](pass75/orders.png), the glint has a minimum size in screen pixels until it reaches its world size limit. [Two seconds later](pass75/after.png), hot seams remain visible in the crater floor. Compare the [previous crater](pass74/after.png). The command trial uses the same [simulation setup](kicks.gd) as round 68. The fixed summit view has no hit in progress.

'''+encounter+'\n\n'+s[s.index('## Footfalls and performance'):]
s=s.replace('through68.md','through72.md').replace('8.5 / 7 in round 72.',ui+' in round 75.').replace('pass72.log','pass75.log').replace('2,135 checks. Graphics had 589','2,144 checks. Graphics had 598').replace('624 comparison','672 comparison').replace('## Footfalls and performance','## Round 72 footfalls and performance')
Path('results.md').write_text(s)
