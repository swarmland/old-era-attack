from pathlib import Path
import html,re
old=Path("through202.md").read_text()
header=old[:old.index('## All ten objectives')].replace('through196.md','through202.md').replace('[Infantry stance]', '[Fire damage](cinder.html) · [Infantry stance]')
scores=Path('scores205.md').read_text()
Path('results.md').write_text(header+scores+'\n'+Path('notes205.md').read_text()+'\n## Round 202\n\n'+old[old.index('[Gemini](p202a.md)'):])
g=Path('through202.html').read_text().replace('href="boots.html">Infantry stance','href="cinder.html">Fire damage</a> · <a href="boots.html">Infantry stance').replace('pass202/','pass205/').replace('p202a.md','p205a.md').replace('p202b.md','p205b.md').replace('Round 202','Round 205').replace('selected value="pass195"','selected value="pass202">Before fire damage changes</option><option value="pass203">Longer fragment trails</option><option value="pass195"').replace("if(key==='battle')btn.click()","if(key==='after')btn.click()").replace('Open Infantry stance for close-ups of the boots on rock.', 'Open Fire damage for three viewpoints and a simulated attack.')
rows=[r for r in scores.splitlines() if r.startswith('| ') and r.count('|')==5][1:]
assert len(rows)==10
body=''.join('<tr>'+''.join('<td>'+html.escape(t.strip())+'</td>' for t in r.split('|')[1:-1])+'</tr>' for r in rows)
Path('index.html').write_text(re.sub('<tbody>.*?</tbody>','<tbody>'+body+'</tbody>',g))
