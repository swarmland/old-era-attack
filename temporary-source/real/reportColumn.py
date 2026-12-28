import sys,re,html
from pathlib import Path as P
n=321
g=sys.argv[1:15]
c=sys.argv[15:]
assert len(g)==len(c)==14
sc=P('scorecourt.py').read_text().replace('277','321').replace('Woodland](wood.html)','Cavalry](column.html)').replace('#woodland-checks','#stride-and-sound').replace('Scaffold, timber and stone show the build stage','Exposed trusses and stone crate convey progress, builder looks idle').replace('Improved courtyard sight line, crowded summit','Crowded summit in a fixed test formation')
sc=re.sub('^issues=.*$',P('columnIssues.py').read_text(),sc,flags=re.M)
exec(sc)
scores=P('scores321.md').read_text()
a=P('through316.html').read_text().replace('pass316/', 'pass321/').replace('p316a.md','p321a.md').replace('p316b.md','p321b.md').replace('Round 316','Round 321').replace('march316.wav','march321.wav').replace('<option selected value="pass304">','<option selected value="pass316">Before cavalry changes</option><option value="pass304">').replace('<option selected value="pass300">','<option selected value="pass316">Before camera changes</option><option value="pass300">').replace("if(key==='orders')btn.click()","if(key==='battle')btn.click()")
a=a.replace('<nav></nav><p>', '<nav></nav><p><a href="column.html">Cavalry</a> · ').replace('Compare the grass around the worker, the materials beside the posts, and the banners on the unfinished wall.', 'Look at the loft, stone courses, and the banner on the stable. Open Hall construction for all three cameras.')
g=re.sub('<h3>Photographic realism.*?<table>', '<table>',a)
s=P('reportcourt.py').read_text()
exec(s[s.index('rows=['):s.index('archive=')]+s[s.index('photo=['):])
old=P('through316.md').read_text()
title=old[:old.index('[Gemini](p316a.md)')].replace('through306.md','through316.md')
text=title.replace('[Ridge camera]', '[Cavalry](column.html) · [Ridge camera]')+scores[scores.index('[Gemini]'):]+'\n'+P('columnNotes.md').read_text()
text+='\n## Round 316\n\n'+old[old.index('[Gemini](p316a.md)'):]
P('results.md').write_text(text)
