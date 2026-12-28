from pathlib import Path
import re
g=Path('clashes.html').read_text().replace('Group orders and damage','Fire and smoke')
g=re.sub('<p>Eight selected.*?</p>',"<p>Drag the divider to compare the same spell in two builds. The revised plume is lower and spreads farther from the centre. Each perspective comes from its own simulation with identical starting orders.</p>",g)
g=re.sub('<nav id="views">.*?</nav>','<nav id="views"><button value="first">First person</button><button value="hero">Hero follow</button><button value="army">Command</button></nav>',g)
g=re.sub('<select.*?</select>','<nav id="times"><button value="reaction">Contact</button><button value="fall">0.20 s later</button></nav>',g)
g=g.replace(":'orders'"," :'army'").replace("let phase=''","let phase='fall'").replace("el('version').onchange=render","")
g=re.sub(" const n=el.*? const b=a===left", " const n=187,left=186,right=187,a=187;\n const b=a===left",g,flags=re.S)
g=g.replace("'clash'+","'crossview'+").replace('clashcheck','plumecheck').replace('four moments per version','six frames per version').replace('href="slopes.html">Summit trials','href="spell186.html">Original sequence')
Path('plume.html').write_text(g)
s=Path('testclash.cjs').read_text().replace(" await p.goto('file://'+__dirname+'/index.html')",""" await p.goto('file://'+__dirname+'/plume.html')
 console.log(await p.evaluate(async()=>{
 let paths=new Set()
 for(let v of document.querySelectorAll('#views button'))for(let t of document.querySelectorAll('#times button')){
  v.click();t.click()
  for(let im of document.images){await im.decode();paths.add(im.src)}
 }
 if(paths.size!==12)throw Error('comparison '+paths.size)
 return '12 comparison frames decoded'
 }))
 await p.goto('file://'+__dirname+'/index.html')""")
Path('testplume.cjs').write_text(s)
