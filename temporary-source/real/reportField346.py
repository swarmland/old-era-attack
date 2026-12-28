import sys,re,html
from pathlib import Path as P
n=346
g=sys.argv[1:15]
c=sys.argv[15:]
assert len(g)==len(c)==14
sc=P('scorecourt.py').read_text().replace('277','346').replace('Woodland](wood.html)','Cavalry spacing](brace.html)').replace('#woodland-checks','#timing-and-sound').replace('Scaffold, timber and stone show the build stage','Exposed trusses and stone crate convey progress, builder looks idle').replace('Improved courtyard sight line, crowded summit','Crowded summit in a fixed test formation')
sc=re.sub('^issues=.*$',P('fieldIssues.py').read_text(),sc,flags=re.M)
exec(sc)
scores=P('scores346.md').read_text()
a=P('through338.html').read_text().replace('pass338/', 'pass346/').replace('p338a.md','p346a.md').replace('p338b.md','p346b.md').replace('Round 338','Round 346').replace('march339.wav','march346.wav').replace('<option selected value="pass334">','<option selected value="pass338">Before portraits</option><option value="pass334">').replace("if(key==='ending')btn.click()","if(key==='battle')btn.click()")
a=a.replace('<nav></nav><p>', '<nav></nav><p><a href="brace.html">Cavalry spacing</a> · ').replace('Compare the grass around the worker, the materials beside the posts, and the banners on the unfinished wall.', 'Look at the loft, stone courses, and the banner on the stable. Open Hall construction for all three cameras.')
a=a.replace('Before portraits</option><option value="pass334">','Before spacing</option><option value="pass341">Flash trial</option><option value="pass344">Diagonal spacing</option><option value="pass345">Downhill stance</option><option value="pass334">')
a=a.replace('<nav></nav><p>', '<nav></nav><p><a href="flare.html">Firelight</a> · ')
a=a.replace('Compare the winning blow and keep behind the hero. Open Cavalry spacing for siege victory and defeat.', 'Open Match endings to inspect the king and keep.')
g=re.sub('<h3>Photographic realism.*?<table>', '<table>',a)
s=P('reportcourt.py').read_text()
exec(s[s.index('rows=['):s.index('archive=')]+s[s.index('photo=['):])
old=P('through338.md').read_text()
title=old[:old.index('[Gemini](p338a.md)')].replace('through334.md','through338.md')
text=title.replace('[Cavalry]', '[Firelight](flare.html) · [Cavalry spacing](brace.html) · [Cavalry]')+scores[scores.index('[Gemini]'):]+'\n'+P('fieldNotes.md').read_text()
text+='\n## Round 338\n\n'+old[old.index('[Gemini](p338a.md)'):]
P('results.md').write_text(text)
