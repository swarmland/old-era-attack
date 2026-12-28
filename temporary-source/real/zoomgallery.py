from pathlib import Path
s=Path('summit93.html').read_text().replace('Summit comparison','Follow camera').replace('The raised summit','Follow camera')
s=s[:s.index('<p>Drag')]+'''<p>Drag to compare close follow on the left with one wheel step out on the right. Both frames come from the same build. The world continues to animate during the half-second zoom.</p>
<div class="controls"><nav id="views"><button value="hero">Bridge</button><button value="site">Construction</button><button value="battle">Summit</button></nav></div>
''' +s[s.index('<div class="readout">'):]
s=s.replace('83 · Original','Close · 23.5°').replace('id="right"></a>', 'id="right">Wider · 30.5°</a>').replace('Revised summit','Wider camera').replace('Original summit','Close camera').replace('Original image coverage','Close image coverage')
s=s[:s.index('<a id="gem"')]+'''<a href="zoom96/map.log">Targeting checks</a></nav></footer>
<script>
'''+s[s.index('const el='):]
s=s[:s.index('const notes=')]+s[s.index('const params='):]
s=s.replace(":'first';",":'hero';")
s=s[:s.index('if(Object.hasOwn')]+s[s.index('function slide'):]
s=s[:s.index(' let n=')]+''' buttons.forEach(btn=>btn.setAttribute('aria-pressed',btn.value===view));
 el('before').src=el('left').href='zoomframes96/'+view+'.png';
 el('after').src=el('right').href='zoomframes96/'+view+'_wide.png';
''' +s[s.rindex(' slide()'):]
s=s.replace("el('version').onchange=render;","")
Path('zoom.html').write_text(s)
p=Path('index.html')
p.write_text(p.read_text().replace('<a href="summit.html">Compare','<a href="zoom.html">Try both camera distances →</a> · <a href="summit.html">Compare'))
p=Path('check95.cjs')
s=p.read_text().replace('}finally{await b.close()',"""await p.goto('file://'+__dirname+'/zoom.html')
console.log('Camera',await p.evaluate(async()=>{
let seen=new Set()
for(let btn of document.querySelectorAll('button')){
btn.click()
for(let img of document.images){await img.decode();if(img.naturalWidth!==1152||!img.src.includes('/'+btn.value))throw Error('camera scene');seen.add(img.src)}
}
let range=document.querySelector('input');range.value=17;range.dispatchEvent(new Event('input'))
if(seen.size!==6||document.getElementById('rule').style.left!=='17%')throw Error('camera comparison')
return seen.size
}))
}finally{await b.close()""")
p.write_text(s)
