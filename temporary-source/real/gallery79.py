from pathlib import Path
from html import escape
p=Path('index.html')
s=Path('through78.html').read_text().replace("'pass78/'","'pass79/'").replace('<option selected value="pass76">','<option selected value="pass78">Before camera and rematch fixes</option><option value="pass76">').replace('p78a.md','p79a.md').replace('p78b.md','p79b.md')
s=s.replace('Look at the slope under the riders. Round 77 added blocky stone shelves. Round 78 varies the shape of each outcrop and softens the edges. Check the orders scene or play the command encounter for the revised route and selection rings.', 'Round 79 aligns the camera with the new summit surface and clears marks between games. Compare the riders and rocks against round 76. Open the three-view encounter to see the same spell from each role.')
rows=Path('results.md').read_text().split('| Objective |')[1].split('## Endings under')[0].strip().splitlines()[2:]
table=''
for row in rows:
 cells=row.strip('|').split('|')
 ratings=cells[-2].strip().split(' / ') if cells[-2].strip()!='Unrated' else ['—','—']
 table+='<tr>'+''.join('<td>'+escape(x.strip())+'</td>' for x in [cells[0],*ratings,cells[-1]])+'</tr>'
s=s[:s.index('<tbody>')+7]+table+s[s.index('</tbody>'):]
p.write_text(s.replace('march54.wav','march72.wav').replace('march53.wav','fast72.wav'))
