from pathlib import Path
import html,re
read=lambda name:Path(name).read_text()
old=read('through169.md')
header=old[:old.index('## All ten objectives')].replace('through157.md','through169.md').replace('[Summit comparison](ground.html)','[Horse stance](rider.html) · [Summit comparison](slopes.html)')
scores=read('scores180.md')
Path('results.md').write_text(header+scores+'\n'+read('notes180.md')+'\n## Previous broad comparison\n\n'+old[old.index('[Gemini](p169a.md)'):])
g=read('through169.html').replace('href="ground.html">Summit comparison','href="rider.html">Horse stance</a> · <a href="slopes.html">Summit comparison').replace('pass169/','pass180/').replace('p169a.md','p180a.md').replace('p169b.md','p180b.md').replace('Round 169','Round 180').replace('selected value="pass157"','selected value="pass169">Before joint and canopy changes</option><option value="pass179">Before turn limit</option><option value="pass175">First loaded stance</option><option value="pass177">Reduced bend</option><option value="pass157"').replace('Compare the framing, the grade beneath the horses and the edge where the rock meets the road.', 'Look at the legs of the grey horse on the left, the shadows under the riders and the stone surface. Open Horse stance above to compare individual joints.')
rows=[r for r in scores.splitlines() if r.startswith('| ') and r.count('|')==5][1:]
assert len(rows)==10
body=''.join('<tr>'+''.join('<td>'+html.escape(t.strip())+'</td>' for t in r.split('|')[1:-1])+'</tr>' for r in rows)
Path('index.html').write_text(re.sub('<tbody>.*?</tbody>','<tbody>'+body+'</tbody>',g))
