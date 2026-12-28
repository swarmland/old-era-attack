from pathlib import Path
from html import escape
p=Path('index.html')
s=Path('through53.html').read_text().replace("'pass52/'","'pass55/'").replace('<option value="pass50">','<option value="pass52">Before the firelight and impact pass</option><option value="pass50">')
s=s.replace('p52a.md','p55a.md').replace('p52b.md','p55b.md')
s=s.replace('Round 52 shows the revised ground, canopy and lighting. The two movement studies cover the heavy hit response.', 'Round 55 tests the new impact lighting and scorched terrain. The simulated fight shows the allied warning and fall in greater detail.')
rows=Path('results.md').read_text().split('| Objective |')[1].split('## Endings under')[0].strip().splitlines()[2:]
table=''
for row in rows:
 cells=row.strip('|').split('|')
 ratings=cells[-2].strip().split(' / ') if cells[-2].strip()!='Unrated' else ['—','—']
 table+='<tr>'+''.join('<td>'+escape(x.strip())+'</td>' for x in [cells[0],*ratings,cells[-1]])+'</tr>'
s=s[:s.index('<tbody>')+7]+table+s[s.index('</tbody>'):]
p.write_text(s)
