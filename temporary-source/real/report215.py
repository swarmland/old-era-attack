from pathlib import Path
import html,re
old=Path("through211.md").read_text()
header=old[:old.index('## All ten objectives')].replace('through209.md','through211.md').replace('[Command view burn detail]', '[Swift pistol](swift.html) · [Command view burn detail]')
scores=Path('scores215.md').read_text()
Path('results.md').write_text(header+scores+'\n'+Path('notes215.md').read_text()+'\n## Round 211\n\n'+old[old.index('[Gemini](p211a.md)'):])
g=Path('through211.html').read_text().replace('href="coals.html">Command view burn detail','href="swift.html">Swift pistol</a> · <a href="coals.html">Command view burn detail').replace('pass211/','pass215/').replace('p211a.md','p215a.md').replace('p211b.md','p215b.md').replace('Round 211','Round 215').replace('selected value="pass209"','selected value="pass211">Original pistol</option><option value="pass214">Earlier glove</option><option value="pass209"').replace("if(key==='after')btn.click()","if(key==='first')btn.click()")
rows=[r for r in scores.splitlines() if r.startswith('| ') and r.count('|')==5][1:]
assert len(rows)==10
body=''.join('<tr>'+''.join('<td>'+html.escape(t.strip())+'</td>' for t in r.split('|')[1:-1])+'</tr>' for r in rows)
Path('index.html').write_text(re.sub('<tbody>.*?</tbody>','<tbody>'+body+'</tbody>',g))
