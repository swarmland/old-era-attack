from pathlib import Path
import html,re
old=Path("through196.md").read_text()
header=old[:old.index('## All ten objectives')].replace('through187.md','through196.md').replace('[Summit and camera trials]', '[Infantry stance](boots.html) · [Infantry across three views](bootviews.html) · [Summit and camera trials]')
scores=Path('scores202.md').read_text()
Path('results.md').write_text(header+scores+'\n'+Path('notes202.md').read_text()+'\n## Round 195\n\n'+old[old.index('[Gemini](p195a.md)'):])
g=Path('through196.html').read_text().replace('href="hill195.html">Summit and camera trials','href="boots.html">Infantry stance</a> · <a href="bootviews.html">Infantry across three views</a> · <a href="hill195.html">Summit and camera trials').replace('pass195/','pass202/').replace('p195a.md','p202a.md').replace('p195b.md','p202b.md').replace('Round 195','Round 202').replace('selected value="pass186"','selected value="pass195">Before the infantry changes</option><option value="pass201">Before contact shadow adjustment</option><option value="pass186"').replace('Open Summit and camera trials to see how the hill changes from all three views.', 'Open Infantry stance for close-ups of the boots on rock.')
rows=[r for r in scores.splitlines() if r.startswith('| ') and r.count('|')==5][1:]
assert len(rows)==10
body=''.join('<tr>'+''.join('<td>'+html.escape(t.strip())+'</td>' for t in r.split('|')[1:-1])+'</tr>' for r in rows)
Path('index.html').write_text(re.sub('<tbody>.*?</tbody>','<tbody>'+body+'</tbody>',g))
