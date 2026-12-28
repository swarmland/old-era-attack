from pathlib import Path
import re,html,sys
n=int(sys.argv[1])
old=Path('through243.md').read_text()
header=old[:old.index('## All ten objectives')].replace('through236.md','through243.md').replace('[Mounted troops]', '[Footing](footing.html) · [Mounted troops]')
scores=Path(f'scores{n}.md').read_text()
header=header[:header.index('The goal remains open.')]+'The goal remains open. Each objective needs at least 8 from both reviewers. Gemini used Antigravity. After round 244 Antigravity reported its Claude quota was exhausted, so rounds 250, 254, 256, 257 and 258 use Claude Code with only the Read tool. Both reviewers received the same PNGs independently. The score target and other verdict were withheld.\n\n'
Path('results.md').write_text(header+scores+'\n'+Path(f'notes{n}.md').read_text()+'\n## Round 243\n\n'+old[old.index('[Gemini](p243a.md)'):])
opts='<option selected value="pass243">Before crest changes</option>'+''.join(f'<option value="pass{v}">Summit trial {v}</option>' for v in [257,256,254,250,244])
g=Path('through243.html').read_text().replace('href="incline.html">Mounted troops','href="footing.html">Footing</a> · <a href="incline.html">Mounted troops').replace('pass243/',f'pass{n}/').replace('p243a.md',f'p{n}a.md').replace('p243b.md',f'p{n}b.md').replace('Round 243',f'Round {n}').replace('<option selected value="pass236"',opts+'<option value="pass236"').replace("if(key==='hero')btn.click()","if(key==='battle')btn.click()").replace('Look at the stone joints and the sheltered edges of the bridge deck.','Compare the sky on the river, the submerged gravel and the edge of the bank. Open Water for three matched views.')
rows=[r for r in scores.splitlines() if r.startswith('| ') and r.count('|')==5][1:]
assert len(rows)==10
body=''.join('<tr>'+''.join('<td>'+html.escape(t.strip())+'</td>' for t in r.split('|')[1:-1])+'</tr>' for r in rows)
Path('index.html').write_text(re.sub('<tbody>.*?</tbody>','<tbody>'+body+'</tbody>',g))
