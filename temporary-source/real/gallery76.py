from pathlib import Path
from html import escape
p=Path('index.html')
s=Path('through75.html').read_text().replace("'pass75/'","'pass76/'").replace('<option selected value="pass72">','<option selected value="pass75">Before contact and framing changes</option><option value="pass72">').replace('p75a.md','p76a.md').replace('p75b.md','p76b.md').replace("if(key==='hero')btn.click()","if(key==='first')btn.click()")
s=s.replace('Round 75 adds visible embers and changes how smoke rises after a spell. Compare the foliage and bridge in hero view against round 72. Choose round 74 for a direct comparison of the hit and its aftermath.', 'Compare the amount of road visible in first person, and the contact shadows under the front mounts in the summit view. Select round 72 to see the older trees and bridge.')
rows=Path('results.md').read_text().split('| Objective |')[1].split('## Endings under')[0].strip().splitlines()[2:]
table=''
for row in rows:
 cells=row.strip('|').split('|')
 ratings=cells[-2].strip().split(' / ') if cells[-2].strip()!='Unrated' else ['—','—']
 table+='<tr>'+''.join('<td>'+escape(x.strip())+'</td>' for x in [cells[0],*ratings,cells[-1]])+'</tr>'
s=s[:s.index('<tbody>')+7]+table+s[s.index('</tbody>'):]
p.write_text(s.replace('march54.wav','march72.wav').replace('march53.wav','fast72.wav'))
