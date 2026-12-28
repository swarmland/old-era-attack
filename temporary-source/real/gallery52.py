from pathlib import Path
from html import escape
p=Path('index.html')
s=Path('through50.html').read_text().replace("'pass50/'","'pass52/'").replace('<option value="pass48">','<option value="pass50">Before the stagger, ground and lighting pass</option><option value="pass48">')
s=s.replace('p50a.md','p52a.md').replace('p50b.md','p52b.md').replace('<a href="outcomes.html">','<a href="livefight.html">Follow a simulated encounter →</a> · <a href="outcomes.html">')
s=s.replace('Round 50 adjusts the follow camera, wet stone, waves and shadows after the first trial.', 'Round 52 shows the revised ground, canopy and lighting. The two movement studies cover the heavy hit response.').replace('The camera moved closer. ', '')
rows=Path('results.md').read_text().split('| Objective |')[1].split('## Endings under')[0].strip().splitlines()[2:]
table=''
for row in rows:
 cells=row.strip('|').split('|')
 ratings=cells[-2].strip().split(' / ') if cells[-2].strip()!='Unrated' else ['—','—']
 table+='<tr>'+''.join('<td>'+escape(x.strip())+'</td>' for x in [cells[0],*ratings,cells[-1]])+'</tr>'
s=s[:s.index('<tbody>')+7]+table+s[s.index('</tbody>'):]
p.write_text(s)
