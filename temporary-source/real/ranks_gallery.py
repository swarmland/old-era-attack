from pathlib import Path
s=Path("zoom.html").read_text().replace("Follow camera","Squad movement")
s=s[:s.index('<p>Drag')]+'''<p>Eight units received the same move order on the same road. Drag to compare the original on the left with the selected formation on the right. Each frame uses the same simulation time in all three cameras.</p>
<div class="controls"><nav id="views"><button value="first">First person</button><button value="hero">Hero follow</button><button value="army">Command</button></nav>
<select id="version" aria-label="Formation"><option value="102">Straight ranks</option><option value="103">Staggered ranks</option><option value="104">Hero clearance</option><option value="105" selected>Wider clearance and contact shadows</option></select></div>
<nav id="times"><button value="advance">1.00 s · Moving</button><button value="arrive">1.95 s · Arriving</button><button value="rest">3.75 s · Holding</button></nav>
<div class="readout"><a id="left">Original</a><a id="right">Selected formation</a></div>
'''+s[s.index('<figure>'):]
s=s.replace('Wider camera','Selected formation').replace('Close camera','Original').replace('Close image','Original image').replace('<a href="zoom96/map.log">Targeting checks</a>','<a id="a">Gemini</a><a id="b">Claude</a>').replace("document.querySelectorAll('button')","document.querySelectorAll('#views button')")
s=s.replace("function render(){","""let phase='rest',times=[...document.querySelectorAll('#times button')];
times.forEach(btn=>btn.onclick=()=>{phase=btn.value;render()})
el('version').onchange=render
function render(){
 const number=el('version').value;
 times.forEach(btn=>btn.setAttribute('aria-pressed',btn.value===phase));
 for(let id of ['a','b'])el(id).href='rankcheck'+number+id+'.md';
""").replace("'zoomframes96/'+view+'.png'","'ranks101/'+view+phase+'.png'").replace("'zoomframes96/'+view+'_wide.png'","'ranks'+number+'/'+view+phase+'.png'")
Path('ranks.html').write_text(s)
s=Path('through100.html').read_text().replace('<nav></nav><p>','<nav></nav><p><a href="ranks.html">Compare squad movement →</a> · ')
Path('index.html').write_text(s)
