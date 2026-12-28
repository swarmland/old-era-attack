import re,json
from pathlib import Path as P
views={'returning':('Spell transitions','The frame the hill rises or disappears. Trial 280 isolates terrain tracking. Trial 283 includes the revised mounted poses. Simulation positions are fixed.','returnAB',{280:[279,279],283:[279,283]},['rise','expire'],6),
'incline':('Cavalry in formation','The same 16 troops on the crest, on the bank and 0.72 seconds into a scripted march. Reviews cover three crest views, the hero on the bank and the first-person and hero march.','slopeAB',{279:[277,277],280:[277,280],282:[277,277],283:[277,283]},['crest','bank','march'],9),
'saddles':('Mounted balance','Inspect the rider and horse in profile and at two oblique angles. The front frame follows the removal of the hill.','saddleAB',{279:[277,277],280:[277,280],281:[277,277],282:[277,282],283:[277,277]},['level','climb','descent','cross','front','rear'],6),
'blade':('Mounted sword drill','A target-free drill sampled at 120 Hz. The frames show the guard, the cue and four points in the swing. The contact pose plays 83 ms after the cue.','bladeAB',{281:[280,280],282:[281,282],283:[282,282],284:[283,284]},['idle','start','wind','contact','follow','recover'],6)}
labels={'idle':'Guard','start':'Cue','wind':'33 ms','contact':'83 ms','follow':'242 ms','recover':'542 ms','expire':'Expiry','cross':'Cross slope'}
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
