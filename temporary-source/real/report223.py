from pathlib import Path
import re,html
old=Path('through219.md').read_text()
header=old[:old.index('## All ten objectives')].replace('through215.md','through219.md').replace('[Rock and footing]', '[Broadleaf trees](leaves.html) · [March](march219.html) · [Combat](hit218.html) · [Rock and footing]')
scores=Path('scores223.md').read_text()
Path('results.md').write_text(header+scores+'\n'+Path('notes223.md').read_text()+'\n## Round 218 and 219\n\n'+old[old.index('[Gemini](p218a.md)'):])
g=Path('through219.html').read_text().replace('href="march219.html">March over','href="leaves.html">Broadleaf trees</a> · <a href="march219.html">March over').replace('pass218/','pass223/').replace('p218a.md','p223a.md').replace('p218b.md','p223b.md').replace('Round 218','Round 223').replace('selected value="pass215"','selected value="pass218">Before canopy updates</option><option value="pass222">Before edge correction</option><option value="pass221">Aligned leaves</option><option value="pass220">First canopy revision</option><option value="pass215"').replace("if(key==='battle')btn.click()","if(key==='first')btn.click()")
rows=[r for r in scores.splitlines() if r.startswith('| ') and r.count('|')==5][1:]
assert len(rows)==10
body=''.join('<tr>'+''.join('<td>'+html.escape(t.strip())+'</td>' for t in r.split('|')[1:-1])+'</tr>' for r in rows)
Path('index.html').write_text(re.sub('<tbody>.*?</tbody>','<tbody>'+body+'</tbody>',g))
