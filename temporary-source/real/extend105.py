from pathlib import Path
s=Path('through100cross.html').read_text().replace('Taking cover</button>', 'Taking cover</button><button value="105">New ranks</button>').replace("'99','100']","'99','100','105']").replace("'100':'Look", "'105':'Watch the three allies approaching in separate lanes. The order uses the new formation layout.','100':'Look")
Path('cross.html').write_text(s)
s=Path('check100.cjs').read_text().replace("'99','100']","'99','100','105']").replace('["pass98"','["pass100","pass98"').replace('n!==832','n!==848')
block="""await p.goto('file://'+__dirname+'/ranks.html')
console.log('Squad',await p.evaluate(async()=>{
let seen=new Set(),version=document.getElementById('version')
for(let opt of version.options){
version.value=opt.value;version.dispatchEvent(new Event('change'))
for(let v of document.querySelectorAll('#views button'))for(let t of document.querySelectorAll('#times button')){
v.click();t.click()
for(let img of document.images){
 await img.decode()
 if(img.naturalWidth!==1152||img.naturalHeight!==720||!img.src.endsWith('/ranks'+(img.id==='before'?'101':version.value)+'/'+v.value+t.value+'.png'))throw Error('squad images')
 seen.add(img.src)
}
}}
let range=document.querySelector('input');range.value=34;range.dispatchEvent(new Event('input'))
if(seen.size!==45||document.getElementById('rule').style.left!=='34%')throw Error('squad slider')
return seen.size
}))
"""
Path('check105.cjs').write_text(s.replace('}finally{await b.close()',block+'}finally{await b.close()'))
s=Path('index.html').read_text().replace('select id="baseline"><option value="pass98"','select id="baseline"><option selected value="pass100">Before stronger contact shadows</option><option value="pass98"').replace('selected value="pass95"','value="pass95"').replace("src='pass100/'","src='pass105/'")
Path('index.html').write_text(s)
