from pathlib import Path
p=Path('roof156.html')
s=p.read_text().replace('Earlier on the left, updated on the right.','Earlier on the left, updated on the right.').replace('Drag to compare the support beams behind the roof tiles.','The first fix left rafters sticking through shingles. The final fit keeps them under the tiles.').replace('<a href="yard.html">Compare the first lift</a>','''<select id="trial" aria-label="Roof comparison"><option value="all">Original vs current</option><option value="156">Support timing</option><option value="157">Rafter fit</option></select><a href="yard.html">First lift</a>''').replace('function render(){','''el("trial").onchange=render;
function render(){''').replace('const left=154,right=156,n=156;', '''const trial=el("trial").value,left=trial==='157'?156:154,right=trial==='156'?156:157,n=trial==='all'?157:Number(trial);
 el('left').textContent='Before · '+left;
 el('right').textContent='After · '+right;''')
s=s.replace("el('note').textContent='The paired reviews cover 63% and 73% completion. A is the earlier frame. B keeps the trusses until the tiles meet at the ridge. The other four stages show the transition.';",'''el('note').textContent=(trial==='all'?'The reviews below cover the final fit compared with the intermediate version. ': '')+(n===156?'A is the original. B keeps the trusses until ridge height.':'A is the fitted roof. B is the intermediate version with exposed beams.')+' Reviewers saw the 63% and 73% frames.';''')
Path('roof157.html').write_text(s)
p=Path('yard.html')
p.write_text(p.read_text().replace('roof156.html','roof157.html').replace('Original vs current','Original vs revised yard').replace('same worksite at two stages.','same worksite at two stages. These trials precede the final roof fit.'))
p=Path('testyard.cjs')
s=p.read_text().replace('roof156.html','roof157.html')
pos=s.index(" for(let v of",s.index("roof157.html"))
s=s[:pos]+''' for(let trial of ['all','156','157']){
 const sel=document.getElementById('trial');sel.value=trial;sel.dispatchEvent(new Event('change'))
'''+s[pos:].replace(" if(set.size!==36)throw Error('Stages"," }\n if(set.size!==54)throw Error('Stages")
Path('test157.cjs').write_text(s)
s=Path('verify156.py').read_text().replace('(156,154,156)]','(156,154,156),(157,157,156)]').replace('n==156','n>=156').replace('final156','final157').replace('for n in [154]:','for n in [154,157]:')
Path('verify157.py').write_text(s)
