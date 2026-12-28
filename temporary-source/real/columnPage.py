from pathlib import Path as P
import re
s=P('inclineRidge.html').read_text()
s=s.replace('Riders on the summit','Cavalry scale and spacing')
s=re.sub('<p>The same formation.*?</p>','<p>Drag across each scene to compare the original horses with the larger mounts. Watch the red riders turn past each other and check the team colors from above. The wide view uses simplified meshes.</p>',s)
s=re.sub('<select .*?</select>', '<select id="version" aria-label="Build"><option value="321">Latest · 321</option><option value="318">Painted helmets · 318</option><option value="317">Larger mounts · 317</option></select>',s)
s=s.replace('<button value="march">','<button value="turn">Turn</button><button value="wide">Wide</button><button value="march">')
s=re.sub('<section .*?</section>', '''<section>
<h2>How close did the horses get?</h2>
<p>Smallest distance between the center lines of two mounts over eighteen frames. The lines run from chest to rump. This measures crowding, not the space between skin surfaces.</p>
<div id="spacing"></div>
<p><a href="axes318.log">Before</a> · <a href="axes321.log">After</a> · <a href="final321/champion.log">Stride and saddle tests</a></p>
</section>''',s,flags=re.S)
bars=[]
for n in (318,319,320,321):
 vals=[float(l.split()[4]) for l in P(f'axes{n}.log').read_text().splitlines() if l.startswith('AXIS ') and int(l.split()[1])>=0 and int(l.split()[3])<8]
 assert len(vals)==18*28
 gap=min(vals)*100
 bars.append(f'<div style="display:flex;align-items:center;gap:10px;margin:.5rem 0"><span>{n}</span><div style="background:#94cbb7;height:13px;width:{gap*1.45}%"></div><b>{gap:.1f} cm</b></div>')
s=s.replace('<div id="spacing"></div>','<div id="spacing">'+''.join(bars)+'</div>')
s=re.sub(' const right=Number.*?;',""" const right=Number(n),left=316,a=right===318?318:316;
 const latest=right===321;
 for(let t of times){
  t.hidden=(t.value==='turn'&&!latest)||(t.value==='wide'&&(!latest||view!=='army'));
  if(t.hidden&&t.value===phase)phase='crest';
 }
 const path=latest?'column':'incline';
 const review=latest?'columnAB':'scaleAB';""",s)
s=s.replace("'gradeAB'+n","review+n").replace("'incline'+left","path+left").replace("'incline'+right","path+right")
s=s.replace("and B ('+b+').';","and B ('+b+'). '+(latest?'The paired review includes all three crest images, first-person march, hero turn and wide command.':'The paired review includes the crest and march in all three views.');")
P('column.html').write_text(s)
