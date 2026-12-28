from pathlib import Path
from html import escape
p=Path('summit.html')
s=Path('summit93.html').read_text().replace('<option value="93">','<option value="94">94 · Resting mounts</option><option selected value="93">').replace('const notes={84:', 'const notes={94:"Compare the head and front legs of the pale horse in hero follow. Both reviewers scored these versions equally.",84:').replace("base=n==='85'?", "base=n==='94'?'93':n==='85'?").replace("a=['84','92']", "a=['84','92','94']")
p.write_text(s)
s=Path('through93.html').read_text().replace("'pass93/'","'pass95/'").replace('<option selected value="pass83">','<option selected value="pass93">Before the lower follow camera</option><option value="pass83">').replace('p93a.md','p95a.md').replace('p93b.md','p95b.md').replace("if(key==='battle')btn.click()", "if(key==='hero')btn.click()")
s=s[:s.index('Round 93 updates')]+"""Round 95 lowers the close follow camera and narrows its lens. Compare Hero, Site and Battle. Read the blind framing reviews by <a href="framecheck95a.md">Gemini</a> and <a href="framecheck95b.md">Claude</a>. """+s[s.index('The goal is 8/10'):]
rows=Path('results.md').read_text().split('| Objective |')[1].split('## Endings under')[0].strip().splitlines()[2:]
table=''
for row in rows:
 cells=row.strip('|').split('|')
 ratings=cells[-2].strip().split(' / ') if cells[-2].strip()!='Unrated' else ['—','—']
 table+='<tr>'+''.join('<td>'+escape(x.strip())+'</td>' for x in [cells[0],*ratings,cells[-1]])+'</tr>'
s=s[:s.index('<tbody>')+7]+table+s[s.index('</tbody>'):]
Path('index.html').write_text(s)
s=Path('verify93.py').read_text().replace("('pass93','p93',8)","('pass93','p93',8),('pass95','p95',8),('grades94','gradecheck94',6),('framing95','framecheck95',6)").replace('(93,83,93)]','(93,83,93),(94,94,93)]')
s+="""
for prefix,number in [('A',93),('B',95)]:
 for key in ['hero','site','battle']:
  assert Path(f'pass{number}/{key}.png').read_bytes()==Path(f'framing95/{prefix}{key}.png').read_bytes()
print('Blind follow comparison verified')
"""
Path('verify95.py').write_text(s)
s=Path('check93.cjs').read_text().replace('["pass83",','["pass93","pass83",').replace('n!==784','n!==800').replace('seen.size!==18','seen.size!==21')
Path('check95.cjs').write_text(s)
