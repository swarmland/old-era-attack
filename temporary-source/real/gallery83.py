from pathlib import Path
from html import escape
p=Path('index.html')
s=Path('through79.html').read_text().replace("'pass79/'","'pass83/'").replace('<option selected value="pass78">','<option selected value="pass79">Before the new outcrops and reactions</option><option value="pass82">Before the boot shadows and stride changes</option><option value="pass78">').replace('p79a.md','p83a.md').replace('p79b.md','p83b.md')
s=s[:s.index('Round 79 aligns')]+"""Rounds 80–83 change the boulders, rider motion and reactions around a spell. Look at the rock beside the bridge in first person. Open the three-view encounter for the newer stride and boot shadows in round 83. """+s[s.index("The goal is 8/10"):]
rows=Path('results.md').read_text().split('| Objective |')[1].split('## Endings under')[0].strip().splitlines()[2:]
table=''
for row in rows:
 cells=row.strip('|').split('|')
 ratings=cells[-2].strip().split(' / ') if cells[-2].strip()!='Unrated' else ['—','—']
 table+='<tr>'+''.join('<td>'+escape(x.strip())+'</td>' for x in [cells[0],*ratings,cells[-1]])+'</tr>'
s=s[:s.index('<tbody>')+7]+table+s[s.index('</tbody>'):]
p.write_text(s.replace('march72.wav','march83.wav').replace('fast72.wav','fast83.wav').replace('march54.wav','march83.wav').replace('march53.wav','fast83.wav'))
