from pathlib import Path
import sys
n=int(sys.argv[1])
versions={224:'Raised edge',225:'Tumbling earth',226:'Cooling soil',227:'Burnt stubble',228:'Shorter grass'}
opts=''.join(f'<option value="{v}">{versions[v]}</option>' for v in range(n,223,-1))
g=Path('coals.html').read_text().replace("Command view burn detail","Displaced soil").replace('spell186.html">Original sequence','coals.html">Earlier burns')
g=g.replace('<div class="controls">','<div class="controls"><select id="trial" aria-label="Revision">'+opts+'</select>').replace('function render(){',"""el('trial').onchange=render;
function render(){""").replace('const n=211,left=207,right=211,a=207;',"""const n=Number(el('trial').value),left=223,right=n,a=n%2===1?n:223;""").replace("?'2.00'","?'2.00'").replace('inspect the horizon through the flame, the soil bank and the charred ground','compare the soil bank and charred ground')
Path('soil.html').write_text(g)
t=Path('testcoals.cjs').read_text().replace('coals.html','soil.html').replace(' for(let c of',''' const trials=document.querySelector('select')
 for(let opt of trials.options){
 trials.value=opt.value
 trials.dispatchEvent(new Event('change'))
 for(let c of''').replace(' if(paths.size!==38)',' }\n if(paths.size!=='+str(19*(n-222))+')').replace("return '38 images decoded'","return [paths.size,'images decoded']")
Path('testsoil.cjs').write_text(t)
