from pathlib import Path
from update_score import score
from data63 import *
s=score(Path('through62.md').read_text(),63,'Dry roadside gravel and skylight',gem,cla,vals)
s=s[:s.index('Round 62 ')] +intro+'''

[First person](pass63/first.png) · [Hero follow](pass63/hero.png) · [Command](pass63/army.png) · [Worksite](pass63/site.png) · [Summit](pass63/battle.png)

The stepping stone material treated low roadside pebbles as wet because their tops sat below its water threshold. The roadside now uses a dry finish and six sides per stone. The [graphics check](final63/graphics.log) counted 103,680 vertices, or 34,560 triangles for 1,920 unindexed stones. The old twelve-sided version used 69,120 triangles for those stones. The same random samples preserve placement. Ambient light energy rose from 0.49 to 0.63.

'''+s[s.index('[Compare mounted units]'):]
s=s.replace('through61.md','through62.md')
i=s.index('Tactical UI readability scored')
j=s.index('The gameplay scores',i)
s=s[:i]+'Tactical UI readability scored '+ui+' in round 63. '+s[j:]
s=s.replace('2,085 checks','2,086 checks').replace('Graphics had 584','Graphics had 585').replace('464 comparison','480 comparison').replace('The latest [gameplay run](pass62.log)','The latest [gameplay run](pass63.log)').replace('Two native headless Ultra runs','Before the gravel change, two native headless Ultra runs')
Path('results.md').write_text(s)
s=s.replace('contacts60.', 'contacts63.').replace('Before the gravel change, two native headless Ultra runs', 'The [latest CPU run](bench63.log) averaged 2.94 ms for first person, 1.76 ms for hero follow and 5.09 ms for command. The state hashes match round 62. The triangle reduction only affects graphics work, which the headless CPU run omits.\n\nBefore the gravel change, two native headless Ultra runs')
Path('results.md').write_text(s)
