from pathlib import Path
import html,re
old=Path("through209.md").read_text()
header=old[:old.index('## All ten objectives')].replace('through207.md','through209.md').replace('[Flame and soil]', '[Command view burn detail](coals.html) · [Flame and soil]')
scores=Path('scores211.md').read_text()
Path('results.md').write_text(header+scores+'\n'+Path('notes211.md').read_text()+'\n## Round 209\n\n'+old[old.index('[Gemini](p209a.md)'):])
g=Path('through209.html').read_text().replace('href="embers.html">Flame and soil','href="coals.html">Command view burn detail</a> · <a href="embers.html">Flame and soil').replace('pass209/','pass211/').replace('p209a.md','p211a.md').replace('p209b.md','p211b.md').replace('Round 209','Round 211').replace('selected value="pass207"','selected value="pass209">Before overhead ash adjustments</option><option value="pass207"')
rows=[r for r in scores.splitlines() if r.startswith('| ') and r.count('|')==5][1:]
assert len(rows)==10
body=''.join('<tr>'+''.join('<td>'+html.escape(t.strip())+'</td>' for t in r.split('|')[1:-1])+'</tr>' for r in rows)
Path('index.html').write_text(re.sub('<tbody>.*?</tbody>','<tbody>'+body+'</tbody>',g))
