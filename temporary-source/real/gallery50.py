from pathlib import Path
from html import escape
p=Path('index.html')
s=Path('through48.html').read_text().replace("'pass48/'","'pass50/'").replace('<option value="pass45">','<option value="pass48">Before projected shadows and contact reactions</option><option value="pass49">First trial with deep hoof shadows</option><option value="pass45">')
s=s.replace('p48a.md','p50a.md').replace('p48b.md','p50b.md')
s=s.replace('In round 48 the two lowest joint scores are 5/10 for hit feedback and weight.', 'Round 50 adjusts the follow camera, wet stone, waves and shadows after the first trial.').replace('Compare the river edges','Compare the ford stones, foot shadows')
rows=Path('results.md').read_text().split('| Objective |')[1].split('## Endings under')[0].strip().splitlines()[2:]
table=''
for row in rows:
 cells=row.strip('|').split('|')
 ratings=cells[-2].strip().split(' / ') if cells[-2].strip()!='Unrated' else ['—','—']
 table+='<tr>'+''.join('<td>'+escape(x.strip())+'</td>' for x in [cells[0],*ratings,cells[-1]])+'</tr>'
s=s[:s.index('<tbody>')+7]+table+s[s.index('</tbody>'):]
p.write_text(s)
