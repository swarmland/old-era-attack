from pathlib import Path as P
import re,json
views={'pavingHit':('Road impacts','The same fire effect on the centre of a cobbled road. Both reviewers compared hot and cold marks.','roadAB',{291:[290,291],292:[290,290],293:[290,293],294:[290,290],295:[290,295]},['hot','cold','burst'],9),
'strike':('Field impacts','A wizard casts a fire spell in a staged battle. Both reviewers compared the smoke and scar frames. The game simulates combat, including the casualties that obscure the impact.','turfAB',{291:[290,290],292:[290,292],293:[290,290],294:[290,294],295:[290,290]},['scar','before','hit','fall','smoke'],15)}
labels={'hot':'1.96 s','cold':'6.44 s','burst':'0.40 s','scar':'Scar · 3.80 s','before':'Before · 0.45 s','hit':'Hit · 0.70 s','fall':'Fall · 0.95 s','smoke':'Smoke · 1.85 s'}
for key,(title,desc,name,trials,poses,count) in views.items():
 path=key+'Review.html'
 s=P('stances.html').read_text().replace('Hillside stance',title)
 s=re.sub('<p>The same 16.*?</p>','<p>'+desc+' Drag the divider or open either image at full size.</p>',s)
 s=re.sub('<option .*?</select>',''.join(f'<option value="{n}">Trial {n}</option>' for n in reversed(trials))+'</select>',s)
 s=re.sub('<nav id="times">.*?</nav>','<nav id="times">'+''.join(f'<button value="{p}">{labels.get(p,p.title())}</button>' for p in poses)+'</nav>',s)
 s=s.replace("phase='crest'","phase='"+poses[0]+"'").replace(":'hero';",":'"+('first' if key=='returning' else 'hero')+"';")
 if key in ['saddles','blade']:
  s=re.sub('<nav id="views">.*?</nav>', '<nav id="views" hidden></nav>',s).replace(":'hero';",":'';")
 s=s.replace(" const left=269,right=Number(n),a=right%2?right:left;"," const right=Number(n),[left,a]=("+json.dumps(trials)+")[n];")
 s=s.replace('slopeAB',name).replace("'incline'","'"+key+"'").replace(' They compared all three crest views, hero on the bank and first person and hero during the march.', '')
 s=re.sub('<a href="[^"]+">[^<]*</a><a href="index.html">All scenes', '<a href="index.html">All scenes',s)
 P(path).write_text(s)
 t=P('teststances.cjs').read_text().replace('stances.html',path).replace('[270]',str(list(trials))).replace('!==18','!=='+str((1+len(trials))*count)).replace("for(let v of document.querySelectorAll('#views button')){\n v.click()","for(let v of [...document.querySelectorAll('#views button'),null]){\n if(v)v.click()")
 P('test'+key+'Review.cjs').write_text(t)
