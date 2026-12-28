import sys,re,html
from pathlib import Path as P
n=329
g=sys.argv[1:15]
c=sys.argv[15:]
assert len(g)==len(c)==14
sc=P('scorecourt.py').read_text().replace('277','329').replace('Woodland](wood.html)','Summit geology](rock.html)').replace('#woodland-checks','#timing-and-sound').replace('Scaffold, timber and stone show the build stage','Exposed trusses and stone crate convey progress, builder looks idle').replace('Improved courtyard sight line, crowded summit','Crowded summit in a fixed test formation')
sc=re.sub('^issues=.*$',P('rockIssues.py').read_text(),sc,flags=re.M)
exec(sc)
scores=P('scores329.md').read_text()
a=P('through324.html').read_text().replace('pass324/', 'pass329/').replace('p324a.md','p329a.md').replace('p324b.md','p329b.md').replace('Round 324','Round 329').replace('march324.wav','march329.wav').replace('<option selected value="pass321">','<option selected value="pass324">Before summit changes</option><option value="pass321">').replace("if(key==='orders')btn.click()","if(key==='battle')btn.click()")
a=a.replace('<nav></nav><p>', '<nav></nav><p><a href="rock.html">Summit geology</a> · ').replace('Compare the grass around the worker, the materials beside the posts, and the banners on the unfinished wall.', 'Look at the loft, stone courses, and the banner on the stable. Open Hall construction for all three cameras.')
a=a.replace('Open Spell impact for the simulation in all three views.', 'Open Summit geology for all three views.').replace('Before summit changes</option>', 'Before summit changes</option><option value="pass325">Deep fractures</option><option value="pass326">Verge trial</option><option value="pass328">Height-aware shadows</option>')
a=a.replace('Open Summit geology for the same slope from all three cameras.', 'Open Summit geology for the same slope from all three cameras.')
g=re.sub('<h3>Photographic realism.*?<table>', '<table>',a)
s=P('reportcourt.py').read_text()
exec(s[s.index('rows=['):s.index('archive=')]+s[s.index('photo=['):])
old=P('through324.md').read_text()
title=old[:old.index('[Gemini](p324a.md)')].replace('through321.md','through324.md')
text=title.replace('[Cavalry]', '[Summit geology](rock.html) · [Cavalry]')+scores[scores.index('[Gemini]'):]+'\n'+P('rockNotes.md').read_text()
text+='\n## Round 324\n\n'+old[old.index('[Gemini](p324a.md)'):]
P('results.md').write_text(text)
