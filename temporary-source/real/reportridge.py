import sys,re,html
from pathlib import Path as P
n=316
g=sys.argv[1:15]
c=sys.argv[15:]
assert len(g)==len(c)==14
sc=P('scorecourt.py').read_text().replace('277','316').replace('Woodland](wood.html)','Ridge camera](inclineRidge.html)').replace('#woodland-checks','#movement-and-sound').replace('Scaffold, timber and stone show the build stage','Exposed trusses and stone crate convey progress, builder looks idle').replace('Improved courtyard sight line, crowded summit','Crowded summit in a fixed test formation')
sc=re.sub('^issues=.*$',P('ridgeIssues.py').read_text(),sc,flags=re.M)
exec(sc)
scores=P('scores316.md').read_text()
a=P('through306.html').read_text().replace('pass304/', 'pass316/').replace('p304a.md','p316a.md').replace('p304b.md','p316b.md').replace('Round 304','Round 316').replace('march304.wav','march316.wav').replace('<option selected value="pass304">','<option selected value="pass316">').replace('<option selected value="pass300">','<option selected value="pass304">Before camera changes</option><option value="pass300">').replace("if(key==='orders')btn.click()","if(key==='battle')btn.click()")
a=a.replace('<nav></nav><p>', '<nav></nav><p><a href="inclineRidge.html">Ridge camera</a> · ').replace('Compare the grass around the worker, the materials beside the posts, and the banners on the unfinished wall.', 'Look at the loft, stone courses, and the banner on the stable. Open Hall construction for all three cameras.')
g=re.sub('<h3>Photographic realism.*?<table>', '<table>',a)
s=P('reportcourt.py').read_text()
exec(s[s.index('rows=['):s.index('archive=')]+s[s.index('photo=['):])
old=P('through306.md').read_text()
title=old[:old.index('[Gemini](p304a.md)')].replace('through300.md','through306.md')
text=title.replace('[Melee impact]', '[Ridge camera](inclineRidge.html) · [Melee impact]')+scores[scores.index('[Gemini]'):]+'\n'+P('ridgeNotes.md').read_text()
text+='\n## Round 304\n\n'+old[old.index('[Gemini](p304a.md)'):]
P('results.md').write_text(text)
