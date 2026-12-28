from pathlib import Path
import re
text=Path('through108.md').read_text()
prior=Path('before110.html').read_text()
summary=Path('detail109.md').read_text().replace('final109/','final110/').replace('2,545','2,546').replace('verified109.log','verified110.log').replace('12 site images','18 site images')
summary=summary.replace('[Native readback]', '''Both reviewers preferred B in the second comparison for all three views. Neither increased whole-scene realism. The table gives structural grounding scores as Gemini / Claude for each version.

| Camera | Before | After |
|---|---|---|
| First person | 5 / 4.5 | 5.5 / 5.5 |
| Hero follow | 5 / 5 | 5.5 / 5.5 |
| Command | 5 / 5 | 6 / 5.5 |

'''+Path('roof110.md').read_text()+'''

[Native readback]''')
intro=text[:text.index('## Movement orders')].replace('[Previous report](through100.md)','[Construction](frame.html) · [Previous report](through108.md)')
ranks=text[text.index('## Movement orders'):text.index('## All ten objectives')]
road=text[text.index('## Road encounter'):text.index('## Test coverage')]
audio=text[text.index('## Movement audio across'):text.index('## What the physical tests establish')]
names=['Camera and perspective','Weight and grounding','Hit feedback','Terrain and water','Spatial audio and footfalls','Construction','Impact marks','Atmosphere and lighting','Commands','Match ending']
exec(Path('scores109.py').read_text())
claude=[7,5,4,6,'Unknown',7,3,7,7,7]
remaining=['Foreground scale','Hoof contact on the summit','Overlapping silhouettes','Abrupt transition to the summit','See separate audio and stride tests','Grass beside footings and timber','Scorch and debris hard to distinguish','Bright sky and flat foliage','Crowded icons','Static backdrop']
rows=list(zip(names,gemini,claude,remaining))
scores='''## All ten objectives

[Gemini](p109a.md) · [Claude](p109b.md) · [Game captures](index.html) · [Sound checks](#movement-audio-across-all-three-views)

The ten topics were reconstructed from the earlier implementation and tests. The broad review covers eight staged scenes in round 109. It uses fixed positions for troops. The road encounter and squad trials use simulation orders. The final roof change was tested separately in round 110.

| Photographic realism | Gemini | Claude |
|---|---|---|
| First person | %s | 5 |
| Hero follow | %s | 6 |
| Command | %s | 6 |

| Objective | Gemini | Claude | Remaining issue |
|---|---|---|---|
'''%tuple(world)+''.join('| '+' | '.join(map(str,row))+' |\n' for row in rows)
Path('results.md').write_text(intro+scores+'\n'+summary+'\n'+ranks+road+audio)
p=Path('index.html')
s=p.read_text()
s=s[:s.index('<h2>Independent ratings')] + '''<h2>Independent ratings · Round 109</h2><p>The staged scenes use fixed troop positions. See the <a href="ranks.html">squad movement</a> and <a href="cross.html?trial=105">road encounter</a> for simulated orders. The <a href="frame.html">roof framing</a> comparison shows the next revision. The <a href="results.md">full report</a> includes three camera scores, the feedback on each test, and separate audio checks.</p>
''' +s[s.index('<table><thead>'):]
s=s[:s.index('<tbody>')+7]+''.join('<tr>'+''.join(f'<td>{col}</td>' for col in row)+'</tr>' for row in rows)+s[s.index('</tbody>'):]
p.write_text(s.replace('p105a.md','p109a.md').replace('p105b.md','p109b.md'))
