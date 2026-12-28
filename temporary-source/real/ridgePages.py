from pathlib import Path as P
import re,json
views={'incline':('Riders on the summit','The same formation at rest, on a second slope and on the march. Camera height, angle, ground materials and poses can differ. The crest and march went to both reviewers. Gemini returned a partial assessment for 307.','gradeAB',{307:[301,301],308:[301,308],309:[301,301],310:[301,310],311:[301,301],312:[301,312],313:[301,301],314:[301,314],315:[301,301],316:[301,316]},['crest','bank','march'],9)}
labels={'hot':'1.96 s','cold':'6.44 s','burst':'0.40 s','scar':'Scar · 3.80 s','before':'Before · 0.45 s','hit':'Hit · 0.70 s','fall':'Fall · 0.95 s','smoke':'Smoke · 1.85 s'}
for key,(title,desc,name,trials,poses,count) in views.items():
 path=key+'Ridge.html'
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
 s=s.replace('<script>',P('ridgeTable.html').read_text()+'</main><script>')
 P(path).write_text(s)
 t=P('teststances.cjs').read_text().replace('stances.html',path).replace('[270]',str(list(trials))).replace('!==18','!=='+str((1+len(trials))*count)).replace("for(let v of document.querySelectorAll('#views button')){\n v.click()","for(let v of [...document.querySelectorAll('#views button'),null]){\n if(v)v.click()")
 P('test'+key+'Ridge.cjs').write_text(t)
