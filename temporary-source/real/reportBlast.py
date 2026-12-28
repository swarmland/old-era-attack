import sys,re,html
from pathlib import Path as P
n=295
g=sys.argv[1:15]
c=sys.argv[15:]
assert len(g)==len(c)==14
sc=P('scorecourt.py').read_text().replace('277','295').replace('Woodland](wood.html)','Road impacts](pavingHitReview.html)').replace('#woodland-checks','#movement-and-sound').replace('Scaffold, timber and stone show the build stage','Plank deck and roof ties distinguish the second lift').replace('Improved courtyard sight line, crowded summit','Crowded summit in a fixed test formation')
sc=sc.replace('Scorch persists but the rim and debris blend into the ground','Broken rim visible on the road, bodies obscure the field impact')
exec(sc)
scores=P('scores295.md').read_text()
a=P('through290.html').read_text().replace('pass290/', 'pass295/').replace('p290a.md','p295a.md').replace('p290b.md','p295b.md').replace('Round 290','Round 295').replace('march290.wav','march295.wav').replace('<option selected value="pass290">','<option selected value="pass295">').replace('<option selected value="pass284">','<option selected value="pass290">Before impact changes</option><option value="pass284">').replace("if(key==='site')btn.click()","if(key==='after')btn.click()")
a=a.replace('<nav></nav><p>', '<nav></nav><p><a href="pavingHitReview.html">Road impacts</a> · <a href="strikeReview.html">Field impacts</a> · ').replace('Compare the grass around the worker, the materials beside the posts, and the banners on the unfinished wall.', 'Look at the loft, stone courses, and the banner on the stable. Open Hall construction for all three cameras.')
g=re.sub('<h3>Photographic realism.*?<table>', '<table>',a)
s=P('reportcourt.py').read_text()
exec(s[s.index('rows=['):s.index('archive=')]+s[s.index('photo=['):])
old=P('through290.md').read_text()
title=old[:old.index('[Gemini](p290a.md)')].replace('through284.md','through290.md')
text=title.replace('[Hall construction]', '[Road impacts](pavingHitReview.html) · [Field impacts](strikeReview.html) · [Hall construction]')+scores[scores.index('[Gemini]'):]+'\n'+P('blastNotes.md').read_text()
text+='\n## Round 290\n\n'+old[old.index('[Gemini](p290a.md)'):]
P('results.md').write_text(text)
