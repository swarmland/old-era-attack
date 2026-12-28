from pathlib import Path as P
import html,re,sys
from horseviews import views
n=284
g=sys.argv[1:15]
c=sys.argv[15:]
assert len(g)==len(c)==14
sc=P('scorecourt.py').read_text().replace('277','284').replace('Woodland](wood.html)','Hill transition](returningReview.html)').replace('#woodland-checks','#motion-tests').replace('Crowding on the summit still obscures contact','Hill transition fixed, horses still overlap in the staged formation').replace('Improved courtyard sight line, crowded summit','Good eye-level framing, steep battle view is crowded')
exec(sc)
scores=P('scores284.md').read_text()
index=P('through277.html').read_text().replace('pass277/', 'pass284/').replace('p277a.md','p284a.md').replace('p277b.md','p284b.md').replace('Round 277','Round 284').replace('march277.wav','march284.wav').replace('value="pass269"','value="pass277">Before mounted changes</option><option value="pass281">Mounted trial 281</option><option value="pass282">Mounted trial 282</option><option value="pass283">Mounted trial 283</option><option value="pass269"').replace("if(key==='first')btn.click()","if(key==='battle')btn.click()")
links=' · '.join(f'<a href="{key}Review.html">{label[0]}</a>' for key,label in views.items())
index=index.replace('<nav></nav><p>', '<nav></nav><p>'+links+' · ')
index=re.sub('<h3>Photographic realism.*?</div></div><table>','<table>',index)
index=re.sub('<h3>Photographic realism.*?<table>', '<table>',index)
g=index
s=P('reportcourt.py').read_text()
exec(s[s.index('rows=['):s.index('archive=')]+s[s.index('photo=['):])
old=P('through277.md').read_text()
title=old[:old.index('[Gemini](p277a.md)')].replace('through269.md','through277.md')
nav=' · '.join(f'[{info[0]}]({key}Review.html)' for key,info in views.items())
text=title.replace('[Paving]',nav+' · [Paving]')+scores[scores.index('[Gemini]'):]+'\n'+P('notes284.md').read_text()
text+='\n## Independent comparisons\n\n| Set | Trial | A and B | Gemini | Claude |\n|---|---|---|---|---|\n'
for key,(name,desc,label,trials,poses,count) in views.items():
 for trial,(left,a) in trials.items():
  b=left if a==trial else trial
  text+=f'| [{name}]({key}Review.html?trial={trial}) | {trial} | {a} and {b} | [Gemini]({label}{trial}a.md) | [Claude]({label}{trial}b.md) |\n'
text+='\nThe eight scenes were also reviewed in [281 by Gemini](p281a.md), [281 by Claude](p281b.md), [282 by Gemini](p282a.md) [282 by Claude](p282b.md), [283 by Gemini](p283a.md) and [283 by Claude](p283b.md).\n\n## Round 277\n\n'+old[old.index('[Gemini](p277a.md)'):]
P('results.md').write_text(text)
