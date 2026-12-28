from pathlib import Path
import re,html,sys
n=int(sys.argv[1])
old=Path('through258.md').read_text()
header=old[:old.index('The goal remains open.')].replace('through243.md','through258.md').replace('[Water]', '[Spell impact](strike.html) · [Water]')
scores=Path(f'scores{n}.md').read_text()
header+='The goal remains open. Each objective needs at least 8 from both reviewers. Gemini used Antigravity and Claude used the read-only Claude Code CLI. Both reviewed the same screenshots independently, without seeing the target or the other review.\n\n'
Path('results.md').write_text(header+scores+'\n'+Path(f'notes{n}.md').read_text()+'\n## Round 258\n\n'+old[old.index('[Gemini](p258a.md)'):])
opts='<option selected value="pass258">Before impact changes</option>'+''.join(f'<option value="pass{v}">Impact trial {v}</option>' for v in range(259,n))
g=Path('through258.html').read_text().replace('href="footing.html">Footing','href="strike.html">Spell impact</a> · <a href="footing.html">Footing').replace('pass258/',f'pass{n}/').replace('p258a.md',f'p{n}a.md').replace('p258b.md',f'p{n}b.md').replace('Round 258',f'Round {n}').replace('<option selected value="pass243"',opts+'<option value="pass243"').replace("if(key==='battle')btn.click()","if(key==='orders')btn.click()").replace('Compare the red bars and damage amounts above the riders. Look for the keep label beside the clock.','Compare the burst at the riders’ feet. Open Spell impact for the simulation in all three views.')
rows=[r for r in scores.splitlines() if r.startswith('| ') and r.count('|')==5][1:]
assert len(rows)==10
body=''.join('<tr>'+''.join('<td>'+html.escape(t.strip())+'</td>' for t in r.split('|')[1:-1])+'</tr>' for r in rows)
Path('index.html').write_text(re.sub('<tbody>.*?</tbody>','<tbody>'+body+'</tbody>',g))
