from pathlib import Path
g=Path('soil.html').read_text().replace('Displaced soil','Regrowth after fire').replace('coals.html">Earlier burns','soil.html">Combat')
g=g[:g.index('<p>')]+'''<p>Compare a fire spell on grass from ignition through recovery. The reviewers saw 2, 7 and 16 seconds. The first and last frames check the undamaged terrain and the return to normal.</p>
<div class="controls"><nav id="views"><button value="first">First person</button><button value="army">Command</button></nav>
<nav id="times">'''+''.join(f'<button value="{k}">{label}</button>' for k,label in zip('start hot cooling cold clear'.split(),['Before','2 seconds','7 seconds','16 seconds','25 seconds']))+'''</nav>'''+g[g.index('</div>\n<div class="readout">'):]
g=g.replace(":'army'"," :'first'").replace("scene='coal',phase='settle'","scene='coalLife',phase='hot'")
g=g[:g.index('const cases=')]+'''function render(){
 const key=view+phase,left=223,right=228,n=228;
 el('left').textContent='Earlier · 223';
 el('right').textContent='Updated · 228';
 el('note').textContent='Reviewers saw the earlier build as A and the updated build as B.';
'''+g[g.index(' times.forEach(btn=>btn.setAttribute'):]
Path('lifesoil.html').write_text(g.replace("'cinder'","'lifeAB'"))
p=Path('soil.html')
p.write_text(p.read_text().replace('coals.html">Earlier burns','lifesoil.html">Regrowth'))
t=Path('testsoil.cjs').read_text()
s=t[:t.index(" await p.goto('file://'+__dirname+'/index")]
s+="""
 await p.goto('file://'+__dirname+'/lifesoil.html')
 console.log(await p.evaluate(async()=>{
 let paths=new Set()
 for(let v of document.querySelectorAll('#views button'))for(let t of document.querySelectorAll('#times button')){
 v.click();t.click()
 for(let im of document.images){await im.decode();paths.add(im.src);if(im.naturalWidth!==1152)throw Error(im.src)}
 }
 if(paths.size!==20)throw Error('recovery '+paths.size)
 return [paths.size,'recovery frames']
 }))
"""
Path('testsoil.cjs').write_text(s+t[t.index(" await p.goto('file://'+__dirname+'/index"):])
