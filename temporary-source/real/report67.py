from pathlib import Path
from update_score import score
from data67 import *
s=score(Path('through66.md').read_text(),67,'Routes beneath health bars and badges',gem,cla,vals)
s=s[:s.index('Round 66 has')]+intro+'''

[Compare all three perspectives](index.html) · [Inspect the full squad order](command.html) · [Command review by Gemini](fieldcheck67a.md) · [Command review by Claude](fieldcheck67b.md)

## Squad order with formation spacing

In the [first encounter](commandfight.gd) each soldier had a scripted march directive to one point. This caused stacking. The [second encounter](dispatch.gd) issued a single squad order. The [game](commandfight67.log) assigned three different positions. The route is now drawn under health bars and hero badges. Since both the order setup and the drawing changed, the two runs cannot isolate the effect of either change.

| Subject | Gemini | Claude |
| --- | --- | --- |
'''+field+'''

Both command runs logged a worker pool allocator error on shutdown after all nine frames were written. Neither headless run establishes smoothness or hardware frame rate. The primary comparison still uses the same eight scenes across three views. The summit shot is a static formation and has no programmed hit.

'''+s[s.index('[Compare command views]'):]
s=s.replace('[Compare command views](index.html) · [Inspect a simulated encounter](command.html)', '[First command experiment](command.html?trial=66)').replace('through63.md','through66.md').replace('The latest [gameplay run](pass66.log)','The latest [gameplay run](pass67.log)').replace('528 comparison','544 comparison')
i=s.index('Tactical UI readability scored')
j=s.index('The gameplay scores',i)
s=s[:i]+'Tactical UI readability scored '+ui+' in round 67. '+s[j:]
Path('results.md').write_text(s)
