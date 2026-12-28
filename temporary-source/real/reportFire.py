import sys,re,html
from pathlib import Path as P
n=324
g=sys.argv[1:15]
c=sys.argv[15:]
assert len(g)==len(c)==14
sc=P('scorecourt.py').read_text().replace('277','324').replace('Woodland](wood.html)','Fire strike](fire.html)').replace('#woodland-checks','#timing-and-sound').replace('Scaffold, timber and stone show the build stage','Exposed trusses and stone crate convey progress, builder looks idle').replace('Improved courtyard sight line, crowded summit','Crowded summit in a fixed test formation')
sc=re.sub('^issues=.*$',P('fireIssues.py').read_text(),sc,flags=re.M)
exec(sc)
scores=P('scores324.md').read_text()
a=P('through321.html').read_text().replace('pass321/', 'pass324/').replace('p321a.md','p324a.md').replace('p321b.md','p324b.md').replace('Round 321','Round 324').replace('march321.wav','march324.wav').replace('<option selected value="pass316">','<option selected value="pass321">Before fire changes</option><option value="pass316">').replace("if(key==='battle')btn.click()","if(key==='orders')btn.click()")
a=a.replace('<nav></nav><p>', '<nav></nav><p><a href="fire.html">Fire strike</a> · ').replace('Compare the grass around the worker, the materials beside the posts, and the banners on the unfinished wall.', 'Look at the loft, stone courses, and the banner on the stable. Open Hall construction for all three cameras.')
a=a.replace('Open Spell impact for the simulation in all three views.', 'Open Fire strike for all three views.').replace('Before fire changes</option>', 'Before fire changes</option><option value="pass322">Long sparks</option><option value="pass323">Short sparks</option>')
g=re.sub('<h3>Photographic realism.*?<table>', '<table>',a)
s=P('reportcourt.py').read_text()
exec(s[s.index('rows=['):s.index('archive=')]+s[s.index('photo=['):])
old=P('through321.md').read_text()
title=old[:old.index('[Gemini](p321a.md)')].replace('through316.md','through321.md')
text=title.replace('[Cavalry]', '[Fire strike](fire.html) · [Cavalry]')+scores[scores.index('[Gemini]'):]+'\n'+P('fireNotes.md').read_text()
text+='\n## Round 321\n\n'+old[old.index('[Gemini](p321a.md)'):]
P('results.md').write_text(text)
