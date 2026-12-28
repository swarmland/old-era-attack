from pathlib import Path
from update_score import score
from data62 import *
s=score(Path('through61.md').read_text(),62,'Varied mounts and weathered roof pitches',gem,cla,vals)
s=s[:s.index('Round 61 ')] +intro+'''

[Compare mounted units](pass62/battle.png) · [Earlier formation](pass61/battle.png) · [Inspect roof weathering](pass62/site.png) · [Earlier roof](pass61/site.png)

Five shared finishes use stable unit IDs and the existing coat texture. The saddle region is masked in the rest pose. Roof tiles vary by course, with wear along the exposed edge, runoff below and patches of moss. The simulated fight and contact tests below predate these two changes.

'''+s[s.index('[Inspect the spell and fall]'):]
s=s.replace('pass61/battle.png)\n\n## Photographic','pass62/battle.png)\n\n## Photographic').replace('through56.md','through61.md')
i=s.index('Tactical UI readability scored')
j=s.index('The gameplay scores',i)
s=s[:i]+'Tactical UI readability scored '+ui+' in round 62. '+s[j:]
s=s.replace('2,074 checks','2,085 checks').replace('champion 274','champion 285').replace('448 comparison','464 comparison')
Path('results.md').write_text(s)
s=s.replace('The CPU run predates the latest camera and fire changes.', '''Two native headless Ultra runs measured CPU updates for first person, hero follow and overhead. The [first run](bench62.log) averaged 4.62, 3.58 and 7.30 ms. The [repeat](repeat62.log) averaged 4.77, 3.17 and 6.17 ms. Simulation hashes matched across those runs. The first-person hash differs from round 38, and load was uncontrolled. These runs were slower and do not establish the cost of any single change or GPU performance.

The following measurements predate the latest camera and fire changes.''')
s=s.replace('Uniform specks around the crater','Repeated specks and weak ground relief').replace('The full [gameplay run](pass55.log)','The latest [gameplay run](pass62.log)')
Path('results.md').write_text(s)
