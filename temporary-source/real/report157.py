from pathlib import Path
import html,re
read=lambda name:Path(name).read_text()
old=read('through148.md')
before=read('scores156.md')
header=old[:old.index('## All ten objectives')].replace('through142.md','through148.md').replace('[Compare scorched ground]', '[Construction](yard.html) · [Roof comparison](roof157.html) · [Compare scorched ground]').replace('[Construction](frame.html)','[Earlier framing](frame.html)')
yard=before[before.index('## Building a hall'):].replace('roof156.html','roof157.html').replace('verified156.log','verified157.log').replace('from 55% through 100% and isolates the change in scaffold timing','from 55% through 100% and isolates changes in scaffold timing and truss fit').replace('both preferred the revision','both preferred the round 154 revision')
scores=read('scores157.md')
Path('results.md').write_text(header+scores+'\n'+yard+read('roofnotes157.md')+'\n## Previous broad comparison\n\n'+old[old.index('[Gemini](p147a.md)'):])
g=read('through148.html').replace('<nav></nav><p>','<nav></nav><p><a href="yard.html">Compare worksites</a> · <a href="roof157.html">Roof sequence</a> · ').replace('pass147/','pass157/').replace('p147','p157').replace('Round 147','Round 157').replace('selected value="pass140"','selected value="pass147">Before worksite changes</option><option value="pass140"').replace("if(key==='after')btn.click()","if(key==='site')btn.click()").replace('The lower rail used to cross the worker at chest height. Look for the open bay and airborne sawdust.','Compare the grass around the worker, the materials beside the posts, and the banners on the unfinished wall.')
rows=[r for r in scores.splitlines() if r.startswith('| ') and r.count('|')==5][1:]
assert len(rows)==10
body=''.join('<tr>'+''.join('<td>'+html.escape(t.strip())+'</td>' for t in r.split('|')[1:-1])+'</tr>' for r in rows)
Path('index.html').write_text(re.sub('<tbody>.*?</tbody>','<tbody>'+body+'</tbody>',g))
