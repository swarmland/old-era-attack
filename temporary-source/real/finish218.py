from pathlib import Path
import re
g=Path('ridge.html').read_text().replace('selected value="217"','selected value="218">Road transition</option><option value="217"').replace('217:[215,217,217]','217:[215,217,217],218:[215,218,215]').replace('href="rider.html">Horse stance','href="hit218.html">Combat')
Path('ridge.html').write_text(g)
g=g.replace('Rock and footing','Reading a hit').replace('href="hit218.html">Combat','href="ridge.html">Rock and footing')
g=g[:g.index('<p>')]+'''<p>The first scene shows a staged group hit. The next nine frames follow a spell in a simulated encounter. Drag across the image or open either full frame. Both reviewers saw the group hit and the 0.65, 0.75 and 0.90 second frames.</p>
<nav id="views">'''+''.join(f'<button value="{k}">{name}</button>' for k,name in zip('orders start windup burst reaction brace recover fight clash end'.split(),['Group hit','0 s','0.55 s','0.65 s','0.75 s','0.90 s','1.15 s','1.60 s','2.45 s','3.95 s']))+'''</nav>
'''+g[g.index('<div class="readout">'):]
g=g[:g.index("let phase=")]+'''function render(){
 el('left').textContent='A · Earlier';
 el('right').textContent='B · Updated';
 for(let id of ['a','b'])el(id).href='contact218'+id+'.md';
 buttons.forEach(btn=>btn.setAttribute('aria-pressed',btn.value===view));
 let key=view==='orders'?'pass':'commandfight';
 el('before').src=el('left').href=key+'217/'+view+'.png';
 el('after').src=el('right').href=key+'218/'+view+'.png';
 slide()
}
'''+g[g.index("buttons.forEach(btn=>btn.onclick"):]
Path('hit218.html').write_text(g.replace(":'first'"," :'orders'"))
t=Path('testridge.cjs').read_text().replace('[216,217]','[216,217,218]').replace('!==18','!==24')
t=t.replace(" await p.goto('file://'+__dirname+'/index.html')",''' await p.goto('file://'+__dirname+'/hit218.html')
 console.log(await p.evaluate(async()=>{
 let set=new Set()
 for(let btn of document.querySelectorAll('#views button')){
 btn.click()
 for(let im of document.images){await im.decode();set.add(im.src)}
 }
 if(set.size!==20)throw Error('combat frames')
 return [set.size,'combat images']
 }))
 await p.goto('file://'+__dirname+'/index.html')''')
Path('testridge.cjs').write_text(t)
p=Path('verifyridge.py')
v=p.read_text().replace('(217,217,215)]','(217,217,215),(218,215,218)]').replace('215,216,217]','215,216,217,218]')
p.write_text(v+'''
def sequence(n):
 s=Path(f'commandfight{n}.log').read_text()
 return [l for l in s.splitlines() if l.startswith(('TIME ','FX '))]
assert sequence(217)==sequence(218) and len(sequence(218))==18
for n,tag in [(217,'A'),(218,'B')]:
 for key in ['orders','burst','reaction','brace']:
  src=Path(('pass' if key=='orders' else 'commandfight')+str(n),key+'.png')
  for reviewer in 'ab':
   assert src.read_bytes()==Path('contact218'+reviewer,tag+src.name).read_bytes()
   assert Path('contact218'+reviewer+'.md').stat().st_size>300
print('Combat event timing and review frames matched')
''')
