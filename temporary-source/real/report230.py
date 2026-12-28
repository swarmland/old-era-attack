from pathlib import Path
import re,html
old=Path('through223.md').read_text()
header=old[:old.index('## All ten objectives')].replace('through219.md','through223.md').replace('[Broadleaf trees]', '[Displaced soil](soil.html) · [Regrowth](lifesoil.html) · [Broadleaf trees]')
scores=Path('scores230.md').read_text()
Path('results.md').write_text(header+scores+'\n'+Path('notes230.md').read_text()+'\n## Round 223\n\n'+old[old.index('[Gemini](p223a.md)'):])
g=Path('through223.html').read_text().replace('href="leaves.html">Broadleaf trees','href="soil.html">Displaced soil</a> · <a href="lifesoil.html">Regrowth</a> · <a href="leaves.html">Broadleaf trees').replace('pass223/','pass230/').replace('p223a.md','p230a.md').replace('p223b.md','p230b.md').replace('Round 223','Round 230').replace('selected value="pass218"','selected value="pass223">Before soil changes</option><option value="pass228">Before overhead correction</option><option value="pass224">Raised edge</option><option value="pass225">Tumbling earth</option><option value="pass226">Cooling soil</option><option value="pass227">First stubble trial</option><option value="pass218"').replace("if(key==='first')btn.click()","if(key==='after')btn.click()")
rows=[r for r in scores.splitlines() if r.startswith('| ') and r.count('|')==5][1:]
assert len(rows)==10
body=''.join('<tr>'+''.join('<td>'+html.escape(t.strip())+'</td>' for t in r.split('|')[1:-1])+'</tr>' for r in rows)
Path('index.html').write_text(re.sub('<tbody>.*?</tbody>','<tbody>'+body+'</tbody>',g))
