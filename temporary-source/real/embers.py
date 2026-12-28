from pathlib import Path
import re,sys
n=int(sys.argv[1])
g=Path('plume.html').read_text().replace('Fire and smoke','Fire and displaced soil').replace('plumecheck','cinder')
g=re.sub('<p>Drag the divider.*?</p>','<p>Drag the divider to inspect the horizon through the flame, the soil bank and the charred ground. Open ground shows a staged spell. The encounter follows a simulated attack and march order. In first person, a passing soldier briefly blocks the view. The road scene uses staged movement.</p>',g)
g=re.sub('<nav id="times">.*?</nav>','<nav id="times"><button value="hit">Early</button><button value="settle">Settling</button><button value="late">Cooling</button></nav><nav id="cases"><button value="coal">Open ground</button><button value="ash">Encounter</button><button value="pass">Road</button></nav>',g)
g=g.replace("let phase='fall'","let scene='coal',phase='hit'").replace("function render(){","""const cases=[...document.querySelectorAll('#cases button')];
cases.forEach(btn=>btn.onclick=()=>{scene=btn.value;render()})
function render(){
 cases.forEach(btn=>btn.setAttribute('aria-pressed',btn.value===scene));
 for(let btn of [...times,...buttons])btn.parentElement.hidden=scene==='pass';
 const key=scene==='pass'?'after':view+phase;
 const elapsed=scene==='pass'?'2.00':(scene==='coal'?{hit:'0.35',settle:'1.75',late:'3.05'}:{hit:'0.95',settle:'1.70',late:'3.05'})[phase];""")
g=g.replace("const n=187,left=186,right=187,a=187;",f"const n={n},left=207,right={n},a=207;").replace('Retained ·','Before ·').replace('Rejected trial ·','Trial ·')
g=re.sub(" el\\('note'\\).*?;", """ el('note').textContent=elapsed+' s '+(scene==='ash'?'on the match clock':'after impact')+'. The blind review covers six pairs. A is '+a+' and B is '+b+'.';""",g)
g=g.replace("'crossview'+","scene+").replace("view+phase+'.png'","key+'.png'").replace('</style>','[hidden]{display:none!important}</style>')
Path('embers.html').write_text(g)
s=Path('testboots.cjs').read_text()
s=s[:s.index(" await p.goto(")]+""" await p.goto('file://'+__dirname+'/embers.html')
 console.log(await p.evaluate(async()=>{
 let paths=new Set()
 for(let c of document.querySelectorAll('#cases button'))for(let v of document.querySelectorAll('#views button'))for(let t of document.querySelectorAll('#times button')){
 c.click();v.click();t.click()
 for(let im of document.images){await im.decode();paths.add(im.src);if(im.naturalWidth!==1152)throw Error(im.src)}
 }
 if(paths.size!==38)throw Error('frames '+paths.size)
 return '38 images decoded'
 }))
"""+s[s.index(" await p.goto('file://'+__dirname+'/index.html')"):].replace('bootviews.html','embers.html')
Path('testembers.cjs').write_text(s)
