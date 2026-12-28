import sys,re,html
from pathlib import Path as P
n=367
g=sys.argv[1:15]
c=sys.argv[15:]
assert len(g)==len(c)==14
sc=P('scorecourt.py').read_text().replace('277','367').replace('Woodland](wood.html)','Summit footing](balance366.html)').replace('#woodland-checks','#timing-and-sound').replace('Scaffold, timber and stone show the build stage','Exposed trusses and stone crate convey progress, builder looks idle').replace('Improved courtyard sight line, crowded summit','Crowded summit in a fixed test formation')
sc=re.sub('^issues=.*$',P('bankIssues.py').read_text(),sc,flags=re.M)
exec(sc)
scores=P('scores367.md').read_text().replace('unchanged scenes','similar scenes')

a=P('through362.html').read_text().replace('pass362/', 'pass367/').replace('p362a.md','p367a.md').replace('p362b.md','p367b.md').replace('Round 362','Round 367').replace('march362.wav','march367.wav').replace('<option selected value="pass350">','<option selected value="pass362">Before river and stance</option><option value="pass350">').replace("if(key==='battle')btn.click()", "if(key==='hero')btn.click()")
a=a.replace('<nav></nav><p>', '<nav></nav><p><a href="bend367.html">River banks</a> · <a href="balance366.html">Standing and marching</a> · ')
g=re.sub('<h3>Photographic realism.*?<table>', '<table>',a)
s=P('reportcourt.py').read_text()
exec(s[s.index('rows=['):s.index('archive=')]+s[s.index('photo=['):])

old=P('through362.md').read_text()
title=old[:old.index('[Gemini](p362a.md)')].replace('through350.md','through362.md')
text=title.replace('[Summit footing]', '[River bends](bend367.html) · [Cavalry and stride](balance366.html) · [Summit footing]')+scores[scores.index('[Gemini]'):]+'\n'+P('bankNotes.md').read_text()
P('results.md').write_text(text)
P('through367.md').write_text(text)
P('through367.html').write_text(P('index.html').read_text())
