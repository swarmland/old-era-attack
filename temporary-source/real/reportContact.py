import sys,re,html
from pathlib import Path as P
n=304
g=sys.argv[1:15]
c=sys.argv[15:]
assert len(g)==len(c)==14
sc=P('scorecourt.py').read_text().replace('277','304').replace('Woodland](wood.html)','Melee impact](sparContact.html)').replace('#woodland-checks','#movement-and-sound').replace('Scaffold, timber and stone show the build stage','Exposed trusses and stone crate convey progress, builder looks idle').replace('Improved courtyard sight line, crowded summit','Crowded summit in a fixed test formation')
sc=sc.replace('Scorch persists but the rim and debris blend into the ground','Broken rim visible on the road, bodies obscure the field impact')
sc=sc.replace('Crowding on the summit still obscures contact','Horses appear to hover on the summit, contact shadows look detached').replace('Broken rim visible on the road, bodies obscure the field impact','Debris visible close up, dark smear from command height').replace('Road reads clearly, pond lacks depth and the summit edge is abrupt','Water lacks reflections, summit rock looks stretched and distant fog cuts off abruptly')
sc=sc.replace('Flash and damage labels are clear, recoil is hard to see','Crowd impact at command scale, separate sword duel below')
if not P('p304a.md').exists():
 sc=sc.replace('p304','p303').replace('round 304.', 'round 303. Round 304 reproduced all eight images byte for byte.')
exec(sc)
scores=P('scores304.md').read_text()
a=P('through300.html').read_text().replace('pass300/', 'pass304/').replace('p300a.md','p304a.md').replace('p300b.md','p304b.md').replace('Round 300','Round 304').replace('march300.wav','march304.wav').replace('<option selected value="pass300">','<option selected value="pass304">').replace('<option selected value="pass295">','<option selected value="pass300">Before melee changes</option><option value="pass295">').replace("if(key==='battle')btn.click()","if(key==='orders')btn.click()")
a=a.replace('<nav></nav><p>', '<nav></nav><p><a href="sparContact.html">Melee impact</a> · <a href="inclineContact.html">Summit spacing</a> · ').replace('Compare the grass around the worker, the materials beside the posts, and the banners on the unfinished wall.', 'Look at the loft, stone courses, and the banner on the stable. Open Hall construction for all three cameras.')
if not P('p304a.md').exists():
 a=a.replace('p304a.md','p303a.md').replace('p304b.md','p303b.md')
g=re.sub('<h3>Photographic realism.*?<table>', '<table>',a)
s=P('reportcourt.py').read_text()
exec(s[s.index('rows=['):s.index('archive=')]+s[s.index('photo=['):])
old=P('through300.md').read_text()
title=old[:old.index('[Gemini](p300a.md)')].replace('through295.md','through300.md')
text=title.replace('[Formation spacing]', '[Melee impact](sparContact.html) · [Summit spacing](inclineContact.html) · [Formation spacing]')+scores[scores.index('[Gemini]'):]+'\n'+P('contactNotes.md').read_text()
text+='\n## Round 300\n\n'+old[old.index('[Gemini](p300a.md)'):]
P('results.md').write_text(text)
