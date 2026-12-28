from pathlib import Path
import html,re
read=lambda name:Path(name).read_text()
old=read('through157.md')
header=old[:old.index('## All ten objectives')].replace('through148.md','through157.md').replace('[Construction]', '[Summit comparison](ground.html) · [Construction]')
scores=read('scores169.md')
Path('results.md').write_text(header+scores+'\n'+read('notes169.md')+'\n## Previous broad comparison\n\n'+old[old.index('[Gemini](p157a.md)'):])
g=read('through157.html').replace('march83.wav','march169.wav').replace('fast83.wav','fast169.wav').replace('<nav></nav><p>','<nav></nav><p><a href="ground.html">Summit comparison</a> · ').replace('pass157/','pass169/').replace('p157a.md','p169a.md').replace('p157b.md','p169b.md').replace('Round 157','Round 169').replace('selected value="pass147"','selected value="pass157">Before slope changes</option><option value="pass168">Before turf changes</option><option value="pass166">Continuous paving trial</option><option value="pass147"').replace("if(key==='site')btn.click()","if(key==='battle')btn.click()").replace('Compare coat colours across the two ranks. The positions are fixed for this test. Check where the hooves meet the slope.','Compare the framing, the grade beneath the horses and the edge where the rock meets the road.').replace('Look for the light segment showing recent damage and the glints around the six troops on the right.', 'Six units took damage. Compare how many numbers cover the troops in the row behind them.')
rows=[r for r in scores.splitlines() if r.startswith('| ') and r.count('|')==5][1:]
assert len(rows)==10
body=''.join('<tr>'+''.join('<td>'+html.escape(t.strip())+'</td>' for t in r.split('|')[1:-1])+'</tr>' for r in rows)
Path('index.html').write_text(re.sub('<tbody>.*?</tbody>','<tbody>'+body+'</tbody>',g))
