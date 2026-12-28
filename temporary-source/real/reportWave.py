import sys,re,html
from pathlib import Path as P
n=334
g=sys.argv[1:15]
c=sys.argv[15:]
assert len(g)==len(c)==14
sc=P('scorecourt.py').read_text().replace('277','334').replace('Woodland](wood.html)','River and spring](wave.html)').replace('#woodland-checks','#timing-and-sound').replace('Scaffold, timber and stone show the build stage','Exposed trusses and stone crate convey progress, builder looks idle').replace('Improved courtyard sight line, crowded summit','Crowded summit in a fixed test formation')
sc=re.sub('^issues=.*$',P('waveIssues.py').read_text(),sc,flags=re.M)
exec(sc)
scores=P('scores334.md').read_text()
a=P('through328.html').read_text().replace('pass328/', 'pass334/').replace('p328a.md','p334a.md').replace('p328b.md','p334b.md').replace('Round 328','Round 334').replace('march328.wav','march334.wav').replace('<option selected value="pass324">','<option selected value="pass328">Before water changes</option><option value="pass324">').replace("if(key==='battle')btn.click()","if(key==='hero')btn.click()")
a=a.replace('<nav></nav><p>', '<nav></nav><p><a href="wave.html">River and spring</a> · ').replace('Compare the grass around the worker, the materials beside the posts, and the banners on the unfinished wall.', 'Look at the loft, stone courses, and the banner on the stable. Open Hall construction for all three cameras.')
a=a.replace('Before water changes</option>', 'Before water changes</option><option value="pass330">Reflections</option><option value="pass331">Wetland plants</option><option value="pass332">Current and spring rim</option><option value="pass333">Wet gravel</option>')
a=a.replace('Open Water for three matched views.', 'Open River and spring to compare all three cameras.')
g=re.sub('<h3>Photographic realism.*?<table>', '<table>',a)
s=P('reportcourt.py').read_text()
exec(s[s.index('rows=['):s.index('archive=')]+s[s.index('photo=['):])
old=P('through328.md').read_text()
title=old[:old.index('[Gemini](p328a.md)')].replace('through324.md','through328.md')
text=title.replace('[Cavalry]', '[River and spring](wave.html) · [Cavalry]')+scores[scores.index('[Gemini]'):]+'\n'+P('waveNotes.md').read_text()
text+='\n## Round 328\n\n'+old[old.index('[Gemini](p328a.md)'):]
P('results.md').write_text(text)
