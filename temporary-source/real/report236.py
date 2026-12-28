from pathlib import Path
import re,html
old=Path('through230.md').read_text()
header=old[:old.index('## All ten objectives')].replace('through223.md','through230.md').replace('[Displaced soil]', '[Mounted troops](incline.html) · [Displaced soil]')
scores=Path('scores236.md').read_text()
Path('results.md').write_text(header+scores+'\n'+Path('notes236.md').read_text()+'\n## Round 230\n\n'+old[old.index('[Gemini](p230a.md)'):])
g=Path('through230.html').read_text().replace('href="soil.html">Displaced soil','href="incline.html">Mounted troops</a> · <a href="soil.html">Displaced soil').replace('pass230/','pass236/').replace('p230a.md','p236a.md').replace('p230b.md','p236b.md').replace('Round 230','Round 236').replace('selected value="pass223"','selected value="pass230">Before mounted changes</option><option value="pass235">Before hero clearance</option><option value="pass232">Before stride correction</option><option value="pass223"').replace("if(key==='after')btn.click()","if(key==='battle')btn.click()")
rows=[r for r in scores.splitlines() if r.startswith('| ') and r.count('|')==5][1:]
assert len(rows)==10
body=''.join('<tr>'+''.join('<td>'+html.escape(t.strip())+'</td>' for t in r.split('|')[1:-1])+'</tr>' for r in rows)
Path('index.html').write_text(re.sub('<tbody>.*?</tbody>','<tbody>'+body+'</tbody>',g))
