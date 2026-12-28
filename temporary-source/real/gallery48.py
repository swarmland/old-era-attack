from pathlib import Path
from html import escape
p=Path('index.html')
s=Path('through45.html').read_text().replace("'pass45/'","'pass48/'").replace('<option value="pass42">','<option value="pass45">Before rock contact and foliage changes</option><option value="pass47">Canopy trial with stretched ivy</option><option value="pass42">')
s=s.replace('<b>LISTEN IN STEREO</b>', '''<h2>Listen to movement</h2><p>Each clip plays infantry on grass, then hooves on grass, paving and water. The last group is on grass at 12 metres. Use headphones for the change of direction.</p>
<div style="display:flex;gap:24px;flex-wrap:wrap"><div><b>NORMAL CADENCE</b><audio preload="metadata" controls src="march54.wav"></audio></div><div><b>FASTER CADENCE</b><audio preload="metadata" controls src="march53.wav"></audio></div></div>
<b>EARLIER STEREO CHECK</b>''').replace('p45a.md','p48a.md').replace('p45b.md','p48b.md')
s=s.replace('The goal is 8/10','In round 48 the two lowest joint scores are 5/10 for hit feedback and weight. The goal is 8/10')
rows=Path('results.md').read_text().split('| Objective |')[1].split('## Endings under')[0].strip().splitlines()[2:]
table=''
for row in rows:
 cells=row.strip('|').split('|')
 ratings=cells[-2].strip().split(' / ') if cells[-2].strip()!='Unrated' else ['—','—']
 table+='<tr>'+''.join('<td>'+escape(x.strip())+'</td>' for x in [cells[0],*ratings,cells[-1]])+'</tr>'
s=s[:s.index('<tbody>')+7]+table+s[s.index('</tbody>'):]
p.write_text(s)
