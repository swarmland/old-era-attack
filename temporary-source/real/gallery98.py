from pathlib import Path
from html import escape
s=Path('cross83.html').read_text().replace('<button value="83">Boot contact</button>','<button value="83">Boot contact</button><button value="96">Lower lens</button><button value="97">Cast and fall</button>').replace("state={trials:'83',roles:'first'","state={trials:'97',roles:'hero'").replace("'82','83']","'82','83','96','97']").replace("let notes={","""let notes={'96':'The close camera cuts the rider off on the right. Compare Hero follow during Impact.','97':'The camera follows the committed spell, and visible falls receive a contact burst. Compare the right edge in Hero follow and the guard under the health bar in Command.',""").replace("links[0].href='crosscheck'+trial+'a.md';links[1].href='crosscheck'+trial+'b.md';","""for(let i of [0,1]){
 links[i].href=(trial==='96'?'contactcheck97':'crosscheck'+trial)+(i?'b':'a')+'.md';
 links[i].textContent=(i?'Claude':'Gemini')+(trial==='96'?' · paired':'')
}""")
Path('cross.html').write_text(s)
s=Path('through95.html').read_text().replace("'pass95/'","'pass98/'").replace('<option selected value="pass93">','<option selected value="pass95">Before individual contact bursts</option><option value="pass93">').replace('p95a.md','p98a.md').replace('p95b.md','p98b.md').replace("if(key==='hero')btn.click()", "if(key==='orders')btn.click()")
s=s[:s.index('Round 95 lowers')]+"""Round 98 updates hit glints, troop health bars and the follow camera during casting. See the <a href="cross.html">simulated encounter</a> and the <a href="impact.html">paired comparison</a>. """+s[s.index('The goal is 8/10'):]
rows=Path('results.md').read_text().split('| Objective |')[1].split('## Endings under')[0].strip().splitlines()[2:]
table=''
for row in rows:
 cells=row.strip('|').split('|')
 ratings=cells[-2].strip().split(' / ') if cells[-2].strip()!='Unrated' else ['—','—']
 table+='<tr>'+''.join('<td>'+escape(x.strip())+'</td>' for x in [cells[0],*ratings,cells[-1]])+'</tr>'
s=s[:s.index('<tbody>')+7]+table+s[s.index('</tbody>'):]
Path('index.html').write_text(s)
s=Path('verify95.py').read_text().replace("('pass95','p95',8)","('pass95','p95',8),('pass98','p98',8),('crossview97','crosscheck97',9),('contactpair97','contactcheck97',6)")
s+="""
for prefix,number in [('A',97),('B',96)]:
 for key in ['hero','first','army']:
  assert Path(f'crossview{number}/{key}reaction.png').read_bytes()==Path(f'contactpair97/{prefix}{key}.png').read_bytes()
a,b=[Path('crossview'+str(i)+'.log').read_text().splitlines() for i in (96,97)]
assert [x for x in a if x.startswith(('TIME ','MARCH ','GOAL '))]==[x for x in b if x.startswith(('TIME ','MARCH ','GOAL '))]
print('Verified contact comparisons and matching encounter times, march goals and sample health')
"""
Path('verify98.py').write_text(s)
s=Path('zoom.html').read_text().replace('Follow camera','Spell impact').replace('Close · 23.5°','Before · B').replace('Wider · 30.5°','After · A').replace('Close camera','Before the change').replace('Wider camera','After the change').replace('Close image coverage','Before image coverage')
s=s[:s.index('<p>Drag')]+'''<p>Compare the same simulated moment 0.75 seconds into the encounter. On the right, the hero camera follows the spell and each visible fall receives a brief flash. Both reviewers saw A on the right and B on the left as separate unlabelled versions.</p>
<div class="controls"><nav id="views"><button value="first">First person</button><button value="hero">Hero follow</button><button value="army">Command</button></nav></div>
'''+s[s.index('<div class="readout">'):]
s=s.replace('Both reviewers saw A on the right and B on the left as separate unlabelled versions.', 'Both reviewers received separate images labelled A and B without the revision numbers.').replace('zoom96/map.log">Targeting checks','cross.html">Full encounter</a> · <a href="contactcheck97a.md">Gemini</a> · <a href="contactcheck97b.md">Claude').replace("'zoomframes96/'+view+'.png'","'crossview96/'+view+'reaction.png'").replace("'zoomframes96/'+view+'_wide.png'","'crossview97/'+view+'reaction.png'")
Path('impact.html').write_text(s)
s=Path('check95.cjs').read_text().replace('["pass93",','["pass95","pass93",').replace('n!==800','n!==816').replace("'82','83']","'82','83','96','97']")
block=s[s.index("await p.goto('file://'+__dirname+'/zoom.html')"):s.index('}finally{await b.close()')]
Path('check98.cjs').write_text(s.replace('}finally{await b.close()',block.replace('zoom.html','impact.html').replace("'Camera'","'Impact'")+'}finally{await b.close()'))
