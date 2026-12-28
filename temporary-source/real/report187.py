from pathlib import Path
import html,re
old=Path("through186.md").read_text()
header=old[:old.index('## All ten objectives')].replace('through180.md','through186.md').replace('[Damage and orders]', '[Fire comparison](plume.html) · [Damage and orders]')
scores=Path("scores187.md").read_text()
Path('results.md').write_text(header+scores+'\n'+Path('notes187.md').read_text()+'\n## Round 186\n\n'+old[old.index('[Gemini](p186a.md)'):])
g=Path("through186.html").read_text().replace('href="clashes.html">Damage and orders','href="plume.html">Fire comparison</a> · <a href="clashes.html">Damage and orders').replace('pass186/','pass187/').replace('p186a.md','p187a.md').replace('p186b.md','p187b.md').replace('Round 186','Round 187').replace('selected value="pass180"','value="pass186">Before plume changes</option><option selected value="pass180"')
rows=[r for r in scores.splitlines() if r.startswith('| ') and r.count('|')==5][1:]
assert len(rows)==10
body=''.join('<tr>'+''.join('<td>'+html.escape(t.strip())+'</td>' for t in r.split('|')[1:-1])+'</tr>' for r in rows)
Path('index.html').write_text(re.sub('<tbody>.*?</tbody>','<tbody>'+body+'</tbody>',g))
