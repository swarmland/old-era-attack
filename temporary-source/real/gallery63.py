from pathlib import Path
from html import escape
p=Path('index.html')
s=Path('through56.html').read_text().replace("'pass55/'","'pass63/'").replace('<option value="pass52">','<option value="pass62">Before dry gravel and skylight</option><option value="pass61">Before the new coats and roof weathering</option><option value="pass55">Before the follow camera adjustment</option><option value="pass52">')
s=s.replace('p55a.md','p63a.md').replace('p55b.md','p63b.md').replace('Round 55 tests the new impact lighting and scorched terrain. The simulated fight shows the allied warning and fall in greater detail.', 'Round 63 tests the roadside gravel and brighter shadows. Choose round 61 to compare the roof and horse coats. Compare the falling mount on flat ground with the full impact in the simulation.')
rows=Path('results.md').read_text().split('| Objective |')[1].split('## Endings under')[0].strip().splitlines()[2:]
table=''
for row in rows:
 cells=row.strip('|').split('|')
 ratings=cells[-2].strip().split(' / ') if cells[-2].strip()!='Unrated' else ['—','—']
 table+='<tr>'+''.join('<td>'+escape(x.strip())+'</td>' for x in [cells[0],*ratings,cells[-1]])+'</tr>'
s=s[:s.index('<tbody>')+7]+table+s[s.index('</tbody>'):]
p.write_text(s)
s=s.replace('<option value="pass61">','<option selected value="pass61">').replace("if(key==='after')btn.click()", "if(key==='battle')btn.click()")
s=s.replace('Compare the infantry stance on the slope and the bands of soil between the rock shelves.', 'Compare coat colours across the two ranks. The positions are fixed for this test. Check where the hooves meet the slope.').replace('Compare the timber bench, grass clearance and sawdust. The worker faces the building using the construction routine in the latest capture.', 'Compare the roof on the right and the gravel in the foreground. The worker on the left is mid-build.').replace('Compare the layered tree lines behind the bridge. The mountains and the water share the same panorama.', 'Look at the gravel on both sides of the path and the shadows beneath the trees.')
p.write_text(s)
