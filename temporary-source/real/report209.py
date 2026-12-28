from pathlib import Path
import html,re
old=Path("through207.md").read_text()
header=old[:old.index('## All ten objectives')].replace('through202.md','through207.md').replace('[Fire damage]', '[Flame and soil](embers.html) · [Fire damage]')
scores=Path('scores209.md').read_text()
Path('results.md').write_text(header+scores+'\n'+Path('notes209.md').read_text()+'\n## Round 207\n\n'+old[old.index('[Gemini](p207a.md)'):])
g=Path('through207.html').read_text().replace('href="cinder.html">Fire damage','href="embers.html">Flame and soil</a> · <a href="cinder.html">Fire damage').replace('pass207/','pass209/').replace('p207a.md','p209a.md').replace('p207b.md','p209b.md').replace('Round 207','Round 209').replace('selected value="pass202"','selected value="pass207">Before flame and soil changes</option><option value="pass202"')
rows=[r for r in scores.splitlines() if r.startswith('| ') and r.count('|')==5][1:]
assert len(rows)==10
body=''.join('<tr>'+''.join('<td>'+html.escape(t.strip())+'</td>' for t in r.split('|')[1:-1])+'</tr>' for r in rows)
Path('index.html').write_text(re.sub('<tbody>.*?</tbody>','<tbody>'+body+'</tbody>',g))
