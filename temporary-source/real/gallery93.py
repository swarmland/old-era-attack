from pathlib import Path
from html import escape
p=Path('index.html')
s=Path('through83.html').read_text().replace("'pass83/'","'pass93/'").replace('<option selected value="pass79">','<option selected value="pass83">Before the summit revisions</option><option value="pass79">').replace('p83a.md','p93a.md').replace('p83b.md','p93b.md')
s=s.replace('<nav></nav><p>','<nav></nav><p><a href="summit.html">Compare the summit in all three views →</a> · ')
s=s[:s.index('Rounds 80–83 change')]+"""Round 93 updates the rock surface, foot contact and posture on the raised terrain. Select Battle or compare the three views in the summit gallery. """+s[s.index('The goal is 8/10'):]
rows=Path('results.md').read_text().split('| Objective |')[1].split('## Endings under')[0].strip().splitlines()[2:]
table=''
for row in rows:
 cells=row.strip('|').split('|')
 ratings=cells[-2].strip().split(' / ') if cells[-2].strip()!='Unrated' else ['—','—']
 table+='<tr>'+''.join('<td>'+escape(x.strip())+'</td>' for x in [cells[0],*ratings,cells[-1]])+'</tr>'
s=s[:s.index('<tbody>')+7]+table+s[s.index('</tbody>'):]
p.write_text(s.replace('march72.wav','march83.wav').replace('fast72.wav','fast83.wav').replace('march54.wav','march83.wav').replace('march53.wav','fast83.wav'))
