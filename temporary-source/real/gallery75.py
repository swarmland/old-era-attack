from pathlib import Path
from html import escape
p=Path('index.html')
s=Path('through72.html').read_text().replace("'pass72/'","'pass75/'").replace('<option selected value="pass68">','<option selected value="pass72">Before forked branches</option><option value="pass73">Before bridge changes</option><option value="pass74">Before impact changes</option><option value="pass68">').replace('p72a.md','p75a.md').replace('p72b.md','p75b.md').replace("if(key==='battle')btn.click()","if(key==='hero')btn.click()")
s=s.replace('Round 72 softens the summit and breaks up the layer of valley mist. Compare the rock ledges below the riders with round 70. In first person, compare the road joints and tree crowns with round 68.', 'Round 75 adds visible embers and changes how smoke rises after a spell. Compare the foliage and bridge in hero view against round 72. Choose round 74 for a direct comparison of the hit and its aftermath.')
rows=Path('results.md').read_text().split('| Objective |')[1].split('## Endings under')[0].strip().splitlines()[2:]
table=''
for row in rows:
 cells=row.strip('|').split('|')
 ratings=cells[-2].strip().split(' / ') if cells[-2].strip()!='Unrated' else ['—','—']
 table+='<tr>'+''.join('<td>'+escape(x.strip())+'</td>' for x in [cells[0],*ratings,cells[-1]])+'</tr>'
s=s[:s.index('<tbody>')+7]+table+s[s.index('</tbody>'):]
p.write_text(s.replace('march54.wav','march72.wav').replace('march53.wav','fast72.wav'))
