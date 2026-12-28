from pathlib import Path
import shutil
d=Path('art/valley-light')
p=d/'compare.html'
s=p.read_text().replace('<option selected value="high">','<option value="high">').replace('</select>', '''<option selected value="lanterns">Lamp towers · Ultra</option>
<option value="simple">Lamp towers · Potato</option>
</select>''')
i=s.index('const scenes=')
s=s[:i]+"""const scenes={gate:'Gateway',pass:'Crossing',forest:'Grove',river:'Ford',city:'Citadel'}
const preset=$('select')
let scene='gate'
function draw(){
 const latest=['lanterns','simple'].includes(preset.value)
 const tag=({valley:'',low:'low',high:'high',lanterns:'high',simple:'low'})[preset.value]
 if(!latest && scene==='gate')scene='pass'
 const grade=tag==='low'?'Potato':'Ultra'
 $('figure').style.aspectRatio=tag?1.6:16/9
 $('footer span').textContent=tag?'1152 × 720':'1280 × 720'
 $('#label').textContent='Previous '+grade
 $('#updated').textContent='Updated '+grade
 const file=tag+scene+'.png'
 const prefix=tag?'citadel/':''
 const previous=scene==='gate'?(tag==='high'?'gate.png':'lowgate.png'):'after-'+file
 $('#old').src=prefix+(latest?previous:'before-'+file)
 $('#current').src=(latest?'lanterns/':prefix)+'after-'+file
 for(const b of document.querySelectorAll('nav button')){
  b.hidden=b.dataset.scene==='gate' && !latest
  b.setAttribute('aria-pressed',b.dataset.scene===scene)
 }
}
"""+s[s.index('for(const [key,name]'):]
s=s[:s.index('if([\'#high')]+"""function readHash(){
 const key=location.hash.slice(1)
 preset.value=['high','low','valley','simple'].includes(key)?key:'lanterns'
 draw()
}
preset.onchange=()=>{location.hash=preset.value;draw()}
window.onhashchange=readHash
"""+s[s.index("$('input').oninput"):]
p.write_text(s.replace('\ndraw()\n</script>','\nreadHash()\n</script>'))
out=d/'lanterns'
out.mkdir(exist_ok=True)
shutil.copyfile('.tmp/lighting/afterlowgate.png',d/'citadel/lowgate.png')
for tag in ['high','low']:
 for scene in ['city','river','pass','forest','gate']:
  file=tag+scene+'.png'
  shutil.copyfile('.tmp/lighting/lantern'+file,out/('after-'+file))
