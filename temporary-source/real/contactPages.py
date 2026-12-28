from pathlib import Path as P
import re,json
views={'incline':('Spacing on steep ground','A sixteen-unit formation at rest and 0.72 seconds into the same march. Only the crest and march went into the paired reviews. Choose a camera and drag the divider.','gradeAB',{301:[300,301]},['crest','bank','march'],9),
'saddles':('Hoof contact and coat detail','The same mounted soldier on a road and three grades. Check the lower legs against their shadows. The rider is also shown from the front and rear.','hoofAB',{301:[300,300]},['climb','descent','cross','level','front','rear'],6), 'spar':('Sword and shield','Seven sampled poses from the same duel. The reviewers saw Load, Contact and Recoil in all three cameras through 304. Trials 305 and 306 isolate the command camera. Time is relative to damage registration.','sparAB',{302:[301,301],303:[302,303],304:[303,303],305:[304,305],306:[305,305]},'approach cue load contact recoil settle ready'.split(),21)}
labels={'approach':'Approach −67 ms','cue':'Cue 0','load':'Load 33 ms','contact':'Contact 83 ms','recoil':'Recoil 183 ms','settle':'Settle 367 ms','ready':'Ready 567 ms','hot':'1.96 s','cold':'6.44 s','burst':'0.40 s','scar':'Scar · 3.80 s','before':'Before · 0.45 s','hit':'Hit · 0.70 s','fall':'Fall · 0.95 s','smoke':'Smoke · 1.85 s'}
for key,(title,desc,name,trials,poses,count) in views.items():
 path=key+'Contact.html'
 s=P('stances.html').read_text().replace('Hillside stance',title)
 s=re.sub('<p>The same 16.*?</p>','<p>'+desc+' Drag the divider or open either image at full size.</p>',s)
 s=re.sub('<option .*?</select>',''.join(f'<option value="{n}">Trial {n}</option>' for n in reversed(trials))+'</select>',s)
 s=re.sub('<nav id="times">.*?</nav>','<nav id="times">'+''.join(f'<button value="{p}">{labels.get(p,p.title())}</button>' for p in poses)+'</nav>',s)
 s=s.replace("phase='crest'","phase='"+poses[0]+"'").replace(":'hero';",":'"+('first' if key=='spar' else 'hero')+"';")
 if key in ['saddles','blade']:
  s=re.sub('<nav id="views">.*?</nav>', '<nav id="views" hidden></nav>',s).replace(":'hero';",":'';")
 s=s.replace(" const left=269,right=Number(n),a=right%2?right:left;"," const right=Number(n),[left,a]=("+json.dumps(trials)+")[n];")
 s=s.replace('slopeAB',name).replace("'incline'","'"+key+"'").replace(' They compared all three crest views, hero on the bank and first person and hero during the march.', '')
 s=re.sub('<a href="[^"]+">[^<]*</a><a href="index.html">All scenes', '<a href="index.html">All scenes',s)
 if key=='spar':
  s=s.replace(":'first';",":'army';").replace("phase='approach'","phase='contact'").replace('<nav id="times">','<button id="play">Replay sampled poses at ⅛ speed</button><nav id="times">').replace('</script>',P('samplePlayer.js').read_text()+'</script>')
  s=s.replace(":'army';",":'first';").replace('<option value="306">','<option value="start">Before and current</option><option value="size">Spark size · 304 and 306</option><option value="306">')
  s=s.replace('const right=Number(n),[left,a]=(', "const right=Number(n)||306,[left,a]=n==='start'?[301,301]:n==='size'?[304,306]:(")
  s=s.replace("el('note').textContent='The reviewers", "el('note').textContent=n==='start'?'Full change. Review links cover the final command comparison.':'The reviewers")
  s=s.replace("'sparAB'+n+id+'.md'", "(Number(n)?'sparAB'+n:'sparkSize306')+id+'.md'")
 P(path).write_text(s)
 t=P('teststances.cjs').read_text().replace('stances.html',path).replace('[270]',str(list(trials))).replace('!==18','!=='+str((1+len(trials))*count)).replace("for(let v of document.querySelectorAll('#views button')){\n v.click()","for(let v of [...document.querySelectorAll('#views button'),null]){\n if(v)v.click()")
 P('test'+key+'Contact.cjs').write_text(t)
