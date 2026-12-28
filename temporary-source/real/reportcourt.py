from pathlib import Path
import re,html,sys
n=int(sys.argv[1])
old=Path('through269.md').read_text()
header=old[:old.index('The goal remains open.')].replace('through262.md','through269.md').replace('[Hillside formations]', '[Paving](paving.html) · [Woodland](wood.html) · [Hillside stance](stances.html) · [Hillside formations]')
scores=Path(f'scores{n}.md').read_text()
header+='The goal remains open. Each objective needs at least 8 from both reviewers. Gemini used Antigravity and Claude used the read-only Claude Code CLI. Both reviewed the same screenshots independently, without seeing the target or the other review.\n\n'
Path('results.md').write_text(header+scores+'\n'+Path(f'notes{n}.md').read_text()+'\n## Round 269\n\n'+old[old.index('[Gemini](p269a.md)'):])
opts='<option selected value="pass269">Before woodland changes</option><option value="pass274">New woodland</option><option value="pass275">Alternate tree shapes</option><option value="pass276">Paving trial</option>'+''.join(f'<option value="pass{v}">Slope trial {v}</option>' for v in [])
g=Path('through269.html').read_text().replace('href="bank.html">Hillside formations','href="paving.html">Paving</a> · <a href="wood.html">Woodland</a> · <a href="stances.html">Hillside stance</a> · <a href="bank.html">Hillside formations').replace('pass269/',f'pass{n}/').replace('p269a.md',f'p{n}a.md').replace('p269b.md',f'p{n}b.md').replace('Round 269',f'Round {n}').replace('<option selected value="pass262"',opts+'<option value="pass262"').replace("if(key==='battle')btn.click()","if(key==='first')btn.click()").replace('Open Hillside formations for the bank and march from all three cameras.', 'Open Woodland for trees from all three cameras.')
rows=[r for r in scores.splitlines() if r.startswith('| ') and r.count('|')==5][1:]
assert len(rows)==10
body=''.join('<tr>'+''.join('<td>'+html.escape(t.strip())+'</td>' for t in r.split('|')[1:-1])+'</tr>' for r in rows)
Path('index.html').write_text(re.sub('<tbody>.*?</tbody>','<tbody>'+body+'</tbody>',g))
page=Path('index.html').read_text().replace('march169.wav','march277.wav').replace('FASTER CADENCE','EARLIER FAST CADENCE')
archive=page[page.index('<nav></nav>')+11:page.index('<label>Compare latest')]
links='<p><a href="curtain.html">Castle camera</a> · <a href="paving.html">Paving</a> · <a href="wood.html">Woodland</a> · <a href="stances.html">Hillside stance</a> · <a href="#scores">All ratings ↓</a></p>'
page=page.replace(archive,links).replace('<details><summary>How','<details><summary>Earlier comparisons</summary>'+archive+'</details><details><summary>How')
photo=[r for r in scores.splitlines() if r.startswith('| ') and r.count('|')==4][1:]
assert len(photo)==3
cards=''.join('<div><b>'+bits[0].upper()+'</b><div>Gemini '+bits[1]+' · Claude '+bits[2]+'</div></div>' for bits in [[t.strip() for t in row.split('|')[1:-1]] for row in photo])
page=page.replace('<table>', '<h3>Photographic realism out of 10</h3><div style="display:flex;gap:2em;flex-wrap:wrap;margin-bottom:24px">'+cards+'</div><h3>Game feel by objective</h3><table>')
Path('index.html').write_text(page)
