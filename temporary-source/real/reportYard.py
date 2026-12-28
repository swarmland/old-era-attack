import sys,re,html
from pathlib import Path as P
n=290
g=sys.argv[1:15]
c=sys.argv[15:]
assert len(g)==len(c)==14
sc=P('scorecourt.py').read_text().replace('277','290').replace('Woodland](wood.html)','Hall construction](yardReview.html)').replace('#woodland-checks','#movement-and-sound').replace('Scaffold, timber and stone show the build stage','Plank deck and roof ties distinguish the second lift').replace('Improved courtyard sight line, crowded summit','Crowded summit in a fixed test formation')
exec(sc)
scores=P('scores290.md').read_text()
a=P('through284.html').read_text().replace('pass284/', 'pass290/').replace('p284a.md','p290a.md').replace('p284b.md','p290b.md').replace('Round 284','Round 290').replace('march284.wav','march290.wav').replace('<option selected value="pass277">','<option selected value="pass284">Before hall changes</option><option value="pass289">First loft trial</option><option value="pass277">').replace("if(key==='battle')btn.click()","if(key==='site')btn.click()")
a=a.replace('<nav></nav><p>', '<nav></nav><p><a href="yardReview.html">Hall construction</a> · ').replace('Compare the grass around the worker, the materials beside the posts, and the banners on the unfinished wall.', 'Look at the loft, stone courses, and the banner on the stable. Open Hall construction for all three cameras.')
g=re.sub('<h3>Photographic realism.*?<table>', '<table>',a)
s=P('reportcourt.py').read_text()
exec(s[s.index('rows=['):s.index('archive=')]+s[s.index('photo=['):])
old=P('through284.md').read_text()
title=old[:old.index('[Gemini](p284a.md)')].replace('through277.md','through284.md')
text=title.replace('[Spell transitions]', '[Hall construction](yardReview.html) · [Spell transitions]')+scores[scores.index('[Gemini]'):]+'\n'+P('yardNotes.md').read_text()
text+='\n## Round 284\n\n'+old[old.index('[Gemini](p284a.md)'):]
P('results.md').write_text(text)
