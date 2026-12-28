import sys,re,html
from pathlib import Path as P
n=350
g=sys.argv[1:15]
c=sys.argv[15:]
assert len(g)==len(c)==14
sc=P('scorecourt.py').read_text().replace('277','350').replace('Woodland](wood.html)','Castle courtyard](keep.html)').replace('#woodland-checks','#timing-and-sound').replace('Scaffold, timber and stone show the build stage','Exposed trusses and stone crate convey progress, builder looks idle').replace('Improved courtyard sight line, crowded summit','Crowded summit in a fixed test formation')
sc=re.sub('^issues=.*$',P('keepIssues.py').read_text(),sc,flags=re.M)
exec(sc)
scores=P('scores350.md').read_text()
a=P('through346.html').read_text().replace('pass346/', 'pass350/').replace('p346a.md','p350a.md').replace('p346b.md','p350b.md').replace('Round 346','Round 350').replace('march346.wav','march350.wav').replace('<option selected value="pass338">','<option selected value="pass346">Before portraits</option><option value="pass338">').replace("if(key==='ending')btn.click()","if(key==='battle')btn.click()")
a=a.replace('<nav></nav><p>', '<nav></nav><p><a href="keep.html">Castle courtyard</a> · ').replace('Compare the grass around the worker, the materials beside the posts, and the banners on the unfinished wall.', 'Look at the loft, stone courses, and the banner on the stable. Open Hall construction for all three cameras.')
a=a.replace('Before portraits</option><option value="pass338">','Before castle</option><option value="pass349">Watch scale</option><option value="pass348">Mosaic and windows</option><option value="pass338">').replace("if(key==='battle')btn.click()", "if(key==='army')btn.click()")
g=re.sub('<h3>Photographic realism.*?<table>', '<table>',a)
s=P('reportcourt.py').read_text()
exec(s[s.index('rows=['):s.index('archive=')]+s[s.index('photo=['):])
old=P('through346.md').read_text()
title=old[:old.index('[Gemini](p346a.md)')].replace('through338.md','through346.md')
text=title.replace('[Fire strike]', '[Castle courtyard](keep.html) · [Fire strike]')+scores[scores.index('[Gemini]'):]+'\n'+P('keepNotes.md').read_text()
P('results.md').write_text(text)
