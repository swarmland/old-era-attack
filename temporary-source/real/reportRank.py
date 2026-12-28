import sys,re,html
from pathlib import Path as P
n=300
g=sys.argv[1:15]
c=sys.argv[15:]
assert len(g)==len(c)==14
sc=P('scorecourt.py').read_text().replace('277','300').replace('Woodland](wood.html)','Formation spacing](inclineSpacing.html)').replace('#woodland-checks','#movement-and-sound').replace('Scaffold, timber and stone show the build stage','Plank deck and roof ties distinguish the second lift').replace('Improved courtyard sight line, crowded summit','Crowded summit in a fixed test formation')
sc=sc.replace('Scorch persists but the rim and debris blend into the ground','Broken rim visible on the road, bodies obscure the field impact')
sc=sc.replace('Crowding on the summit still obscures contact','Hero clearer on the march, forelegs overlap in first person').replace('Broken rim visible on the road, bodies obscure the field impact','Debris visible close up, dark smear from command height').replace('Road reads clearly, pond lacks depth and the summit edge is abrupt','The summit still looks smooth and the stream lacks depth')
exec(sc)
scores=P('scores300.md').read_text()
a=P('through295.html').read_text().replace('pass295/', 'pass300/').replace('p295a.md','p300a.md').replace('p295b.md','p300b.md').replace('Round 295','Round 300').replace('march295.wav','march300.wav').replace('<option selected value="pass295">','<option selected value="pass300">').replace('<option selected value="pass290">','<option selected value="pass295">Before spacing changes</option><option value="pass290">').replace("if(key==='after')btn.click()","if(key==='battle')btn.click()")
a=a.replace('<nav></nav><p>', '<nav></nav><p><a href="inclineSpacing.html">Formation spacing</a> · <a href="saddlesSpacing.html">Hoof contact</a> · ').replace('Compare the grass around the worker, the materials beside the posts, and the banners on the unfinished wall.', 'Look at the loft, stone courses, and the banner on the stable. Open Hall construction for all three cameras.')
g=re.sub('<h3>Photographic realism.*?<table>', '<table>',a)
s=P('reportcourt.py').read_text()
exec(s[s.index('rows=['):s.index('archive=')]+s[s.index('photo=['):])
old=P('through295.md').read_text()
title=old[:old.index('[Gemini](p295a.md)')].replace('through290.md','through295.md')
text=title.replace('[Road impacts]', '[Formation spacing](inclineSpacing.html) · [Hoof contact](saddlesSpacing.html) · [Road impacts]')+scores[scores.index('[Gemini]'):]+'\n'+P('rankNotes.md').read_text()
text+='\n## Round 295\n\n'+old[old.index('[Gemini](p295a.md)'):]
P('results.md').write_text(text)
