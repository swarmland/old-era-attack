from pathlib import Path
import html,re
old=Path("through187.md").read_text()
header=old[:old.index('## All ten objectives')].replace('through180.md','through187.md').replace('[Fire comparison]', '[Summit and camera trials](hill195.html) · [Fire comparison]')
scores=Path("scores195.md").read_text()
Path('results.md').write_text(header+scores+'\n'+Path('notes195.md').read_text()+'\n## Round 186\n\n'+old[old.index('[Gemini](p186a.md)'):])
g=Path("through187.html").read_text().replace('href="plume.html">Fire comparison','href="hill195.html">Summit and camera trials</a> · <a href="plume.html">Fire comparison').replace('pass186/','pass195/').replace('p186a.md','p195a.md').replace('p186b.md','p195b.md').replace('Round 186','Round 195').replace('selected value="pass180"','selected value="pass186">Before slope and camera changes</option><option value="pass194">Paving over the crest</option><option value="pass180"').replace("if(key==='orders')btn.click()", "if(key==='battle')btn.click()").replace('Open Horse stance above to compare individual joints.', 'Open Summit and camera trials to see how the hill changes from all three views.')
rows=[r for r in scores.splitlines() if r.startswith('| ') and r.count('|')==5][1:]
assert len(rows)==10
body=''.join('<tr>'+''.join('<td>'+html.escape(t.strip())+'</td>' for t in r.split('|')[1:-1])+'</tr>' for r in rows)
Path('index.html').write_text(re.sub('<tbody>.*?</tbody>','<tbody>'+body+'</tbody>',g))
