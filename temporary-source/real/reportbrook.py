from pathlib import Path
import re,html,sys
n=int(sys.argv[1])
old=Path('through236.md').read_text()
header=old[:old.index('## All ten objectives')].replace('through230.md','through236.md').replace('[Mounted troops]', '[Water](brook.html) · [Mounted troops]')
scores=Path(f'scores{n}.md').read_text()
Path('results.md').write_text(header+scores+'\n'+Path(f'notes{n}.md').read_text()+'\n## Round 236\n\n'+old[old.index('[Gemini](p236a.md)'):])
opts='<option selected value="pass236">Before water changes</option>'+''.join(f'<option value="pass{v}">Water trial {v}</option>' for v in range(n-1,237,-1))
g=Path('through236.html').read_text().replace('href="incline.html">Mounted troops','href="brook.html">Water</a> · <a href="incline.html">Mounted troops').replace('pass236/',f'pass{n}/').replace('p236a.md',f'p{n}a.md').replace('p236b.md',f'p{n}b.md').replace('Round 236',f'Round {n}').replace('<option selected value="pass230"',opts+'<option value="pass230"').replace("if(key==='battle')btn.click()","if(key==='hero')btn.click()").replace('Look at the stone joints and the sheltered edges of the bridge deck.','Compare the sky on the river, the submerged gravel and the edge of the bank. Open Water for three matched views.')
rows=[r for r in scores.splitlines() if r.startswith('| ') and r.count('|')==5][1:]
assert len(rows)==10
body=''.join('<tr>'+''.join('<td>'+html.escape(t.strip())+'</td>' for t in r.split('|')[1:-1])+'</tr>' for r in rows)
Path('index.html').write_text(re.sub('<tbody>.*?</tbody>','<tbody>'+body+'</tbody>',g))
