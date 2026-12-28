from pathlib import Path
from html import escape
p=Path('index.html')
s=Path('through56.html').read_text().replace("'pass55/'","'pass61/'").replace('<option value="pass52">','<option value="pass55">Before the follow camera adjustment</option><option value="pass52">')
s=s.replace('p55a.md','p61a.md').replace('p55b.md','p61b.md').replace('Round 55 tests the new impact lighting and scorched terrain. The simulated fight shows the allied warning and fall in greater detail.', 'Round 61 changes close follow framing and ground cover. Compare the falling mount on flat ground with the full impact in the simulation.')
rows=Path('results.md').read_text().split('| Objective |')[1].split('## Endings under')[0].strip().splitlines()[2:]
table=''
for row in rows:
 cells=row.strip('|').split('|')
 ratings=cells[-2].strip().split(' / ') if cells[-2].strip()!='Unrated' else ['—','—']
 table+='<tr>'+''.join('<td>'+escape(x.strip())+'</td>' for x in [cells[0],*ratings,cells[-1]])+'</tr>'
s=s[:s.index('<tbody>')+7]+table+s[s.index('</tbody>'):]
p.write_text(s)
