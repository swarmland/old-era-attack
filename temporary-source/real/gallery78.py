from pathlib import Path
from html import escape
p=Path('index.html')
s=Path('through76.html').read_text().replace("'pass76/'","'pass78/'").replace('<option selected value="pass75">','<option selected value="pass76">Before the new stone shelves and hoof placement</option><option value="pass77">Before changes to the stone shapes and orders</option><option value="pass75">').replace('p76a.md','p78a.md').replace('p76b.md','p78b.md').replace("if(key==='first')btn.click()","if(key==='battle')btn.click()")
s=s.replace('Compare the amount of road visible in first person, and the contact shadows under the front mounts in the summit view. Select round 72 to see the older trees and bridge.', 'Look at the slope under the riders. Round 77 added blocky stone shelves. Round 78 varies the shape of each outcrop and softens the edges. Check the orders scene or play the command encounter for the revised route and selection rings.')
s=s.replace('<a href="command.html">','<a href="cross.html">Three views of the encounter →</a> · <a href="command.html">')
rows=Path('results.md').read_text().split('| Objective |')[1].split('## Endings under')[0].strip().splitlines()[2:]
table=''
for row in rows:
 cells=row.strip('|').split('|')
 ratings=cells[-2].strip().split(' / ') if cells[-2].strip()!='Unrated' else ['—','—']
 table+='<tr>'+''.join('<td>'+escape(x.strip())+'</td>' for x in [cells[0],*ratings,cells[-1]])+'</tr>'
s=s[:s.index('<tbody>')+7]+table+s[s.index('</tbody>'):]
p.write_text(s.replace('march54.wav','march72.wav').replace('march53.wav','fast72.wav'))
