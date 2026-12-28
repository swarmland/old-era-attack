import sys,re,html
from pathlib import Path as P
n=362
g=sys.argv[1:15]
c=sys.argv[15:]
assert len(g)==len(c)==14
sc=P('scorecourt.py').read_text().replace('277','362').replace('Woodland](wood.html)','Summit footing](shade.html)').replace('#woodland-checks','#timing-and-sound').replace('Scaffold, timber and stone show the build stage','Exposed trusses and stone crate convey progress, builder looks idle').replace('Improved courtyard sight line, crowded summit','Crowded summit in a fixed test formation')
sc=re.sub('^issues=.*$',P('shadeIssues.py').read_text(),sc,flags=re.M)
exec(sc)
scores=P('scores362.md').read_text().replace('unchanged scenes','similar scenes')
a=P('through350.html').read_text().replace('pass350/', 'pass362/').replace('p350a.md','p362a.md').replace('p350b.md','p362b.md').replace('Round 350','Round 362').replace('march350.wav','march362.wav').replace('<option selected value="pass346">','<option selected value="pass350">Before portraits</option><option value="pass346">').replace("if(key==='ending')btn.click()","if(key==='battle')btn.click()")
a=a.replace('<nav></nav><p>', '<nav></nav><p><a href="shade.html">Summit footing</a> · <a href="ward.html">Shield reach</a> · ').replace('Compare the grass around the worker, the materials beside the posts, and the banners on the unfinished wall.', 'Look at the loft, stone courses, and the banner on the stable. Open Hall construction for all three cameras.')
a=a.replace('Before portraits</option><option value="pass346">','Before footing</option><option value="pass352">Lighting trial</option><option value="pass353">Resting pose</option><option value="pass355">Unit contact</option><option value="pass360">Angled guard</option><option value="pass359">Wrist reset</option><option value="pass358">Shield reach</option><option value="pass346">').replace("if(key==='army')btn.click()", "if(key==='battle')btn.click()")
g=re.sub('<h3>Photographic realism.*?<table>', '<table>',a)
s=P('reportcourt.py').read_text()
exec(s[s.index('rows=['):s.index('archive=')]+s[s.index('photo=['):])
old=P('through350.md').read_text()
title=old[:old.index('[Gemini](p350a.md)')].replace('through346.md','through350.md')
text=title.replace('[Castle courtyard]', '[Summit footing](shade.html) · [Shield reach](ward.html) · [Castle courtyard]')+scores[scores.index('[Gemini]'):]+'\n'+P('shadeNotes.md').read_text()
P('results.md').write_text(text)
