from pathlib import Path
import html,re
read=lambda name:Path(name).read_text()
old=read('through180.md')
header=old[:old.index('## All ten objectives')].replace('through169.md','through180.md').replace('[Horse stance]', '[Damage and orders](clashes.html) · [Simulated encounter](spell186.html) · [Horse stance]')
scores=read('scores186.md')
Path('results.md').write_text(header+scores+'\n'+read('notes186.md')+'\n## Round 180\n\n'+old[old.index('[Gemini](p180a.md)'):])
g=read('through180.html').replace('href="rider.html">Horse stance','href="clashes.html">Damage and orders</a> · <a href="spell186.html">Simulated encounter</a> · <a href="rider.html">Horse stance').replace('pass180/','pass186/').replace('p180a.md','p186a.md').replace('p180b.md','p186b.md').replace('Round 180','Round 186').replace('selected value="pass169"','selected value="pass180">Before HUD, canopy and paving changes</option><option value="pass185">Before per-unit label</option><option value="pass169"').replace('Six units took damage. Compare how many numbers cover the troops in the row behind them.', 'Compare the red bars and damage amounts above the riders. Look for the keep label beside the clock.')
rows=[r for r in scores.splitlines() if r.startswith('| ') and r.count('|')==5][1:]
assert len(rows)==10
body=''.join('<tr>'+''.join('<td>'+html.escape(t.strip())+'</td>' for t in r.split('|')[1:-1])+'</tr>' for r in rows)
Path('index.html').write_text(re.sub('<tbody>.*?</tbody>','<tbody>'+body+'</tbody>',g).replace("if(key==='battle')btn.click()", "if(key==='orders')btn.click()"))
