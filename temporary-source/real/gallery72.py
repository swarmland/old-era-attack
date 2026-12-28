from pathlib import Path
from html import escape
p=Path('index.html')
s=Path('through68.html').read_text().replace("'pass68/'","'pass72/'").replace('<option selected value="pass63">','<option selected value="pass68">Before canopy and rock detail</option><option value="pass69">Before road relief and softer shadows</option><option value="pass71">Rejected steep ledges</option><option value="pass70">Before asymmetric ledges</option><option value="pass63">').replace('p68a.md','p72a.md').replace('p68b.md','p72b.md').replace("if(key==='orders')btn.click()","if(key==='battle')btn.click()")
s=s.replace('Round 68 adds directional dust to the health and order changes. The worksite has an open bay. The separate command encounter tests these changes in a running match.', 'Round 72 softens the summit and breaks up the layer of valley mist. Compare the rock ledges below the riders with round 70. In first person, compare the road joints and tree crowns with round 68.')
rows=Path('results.md').read_text().split('| Objective |')[1].split('## Endings under')[0].strip().splitlines()[2:]
table=''
for row in rows:
 cells=row.strip('|').split('|')
 ratings=cells[-2].strip().split(' / ') if cells[-2].strip()!='Unrated' else ['—','—']
 table+='<tr>'+''.join('<td>'+escape(x.strip())+'</td>' for x in [cells[0],*ratings,cells[-1]])+'</tr>'
s=s[:s.index('<tbody>')+7]+table+s[s.index('</tbody>'):]
p.write_text(s.replace('march54.wav','march72.wav').replace('march53.wav','fast72.wav'))
