import sys,re,html
from pathlib import Path as P
n=337
g=sys.argv[1:15]
c=sys.argv[15:]
assert len(g)==len(c)==14
sc=P('scorecourt.py').read_text().replace('277','337').replace('Woodland](wood.html)','Match endings](honors.html)').replace('#woodland-checks','#timing-and-sound').replace('Scaffold, timber and stone show the build stage','Exposed trusses and stone crate convey progress, builder looks idle').replace('Improved courtyard sight line, crowded summit','Crowded summit in a fixed test formation')
sc=re.sub('^issues=.*$',P('endIssues.py').read_text(),sc,flags=re.M)
exec(sc)
scores=P('scores337.md').read_text()
a=P('through334.html').read_text().replace('pass334/', 'pass337/').replace('p334a.md','p337a.md').replace('p334b.md','p337b.md').replace('Round 334','Round 337').replace('march334.wav','march337.wav').replace('<option selected value="pass328">','<option selected value="pass334">Before portraits</option><option value="pass328">').replace("if(key==='hero')btn.click()","if(key==='ending')btn.click()")
a=a.replace('<nav></nav><p>', '<nav></nav><p><a href="honors.html">Match endings</a> · ').replace('Compare the grass around the worker, the materials beside the posts, and the banners on the unfinished wall.', 'Look at the loft, stone courses, and the banner on the stable. Open Hall construction for all three cameras.')
a=a.replace('Before portraits</option>', 'Before portraits</option><option value="pass336">First portrait pass</option>')
a=a.replace('Open Water for three matched views.', 'Open Match endings to compare all three cameras.')
g=re.sub('<h3>Photographic realism.*?<table>', '<table>',a)
s=P('reportcourt.py').read_text()
exec(s[s.index('rows=['):s.index('archive=')]+s[s.index('photo=['):])
old=P('through334.md').read_text()
title=old[:old.index('[Gemini](p334a.md)')].replace('through328.md','through334.md')
text=title.replace('[Cavalry]', '[Match endings](honors.html) · [Cavalry]')+scores[scores.index('[Gemini]'):]+'\n'+P('endNotes.md').read_text()
text+='\n## Round 334\n\n'+old[old.index('[Gemini](p334a.md)'):]
P('results.md').write_text(text)
