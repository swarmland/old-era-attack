const {chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
(async()=>{let b=await chromium.launch({channel:'chrome',headless:true,args:['--mute-audio','--disable-background-networking']});try{
let p=await b.newPage();await p.goto('file://'+__dirname+'/index.html')
let count=await p.evaluate(async()=>{let n=0;for(let value of ["pass127","pass125","pass109","pass105","pass100","pass98","pass95","pass93","pass83","pass82","pass79","pass78","pass77","pass76","pass75","pass74","pass73","pass72","pass71","pass70","pass69","pass68","pass67","pass66","pass65","pass64","pass63","pass62","pass61","pass55","pass52","pass50","pass48","pass49","pass45","pass47","pass42","pass39","pass35","pass31","pass24","pass23","pass21","pass22","pass18","pass19","pass20","pass17","pass15","pass16","pass14","pass13","pass12","pass11","pass9","pass10","pass2"]){let base=document.querySelector("select");base.value=value;base.onchange();for(let button of document.querySelectorAll("button")){
button.click();for(let img of document.images){await img.decode();if(img.naturalWidth!==1152)throw Error('size');n++}}}
let s=document.querySelector('input');s.value=23;s.dispatchEvent(new Event('input'));if(document.getElementById('rule').style.left!=='23%')throw Error('slider');
if(n!==912 || document.querySelectorAll('#scores tbody tr').length!==10)throw Error('scoreboard or comparison count')
const audios=Array.from(document.querySelectorAll('audio'))
if(audios.length!==3 || audios.some(audio=>!(audio.duration>7)))throw Error('audio metadata')
return [n,audios.map(audio=>audio.duration)]})
console.log('images and audio',count)
await p.goto('file://'+__dirname+'/sequence.html')
console.log('Sequence frames',await p.evaluate(async()=>{
let files=new Set()
for(let old of ["sequence13","sequence14","walk15","walk21","walk22","walk23","walk33","walk34","walk35","walk38","walk50","walk51","walk52"]){let toggle=document.querySelector("#old");toggle.value=old;toggle.onchange()
for(let btn of document.querySelectorAll('button')){
btn.click();let img=document.querySelector('img');await img.decode();if(img.naturalWidth!==1152)throw Error('frame')
files.add(img.src)
}
}
let wipe=document.getElementById('wipe');wipe.value=44;wipe.oninput()
await document.getElementById('prior').decode()
if(document.querySelector('i').style.left!=='44%')throw Error('wipe')
if(files.size!==117)throw Error('duplicate')
return files.size}))
await p.goto('file://'+__dirname+'/outcomes.html')
console.log('Result frames',await p.evaluate(async()=>{
let seen=new Set()
for(let mode of document.querySelectorAll('#modes button')){
mode.click()
for(let t of document.querySelectorAll('#times button')){
t.click();let img=document.querySelector('img');await img.decode()
if(img.naturalWidth!==1152||img.naturalHeight!==720)throw Error('outcome size')
seen.add(img.src)}}
if(seen.size!==13)throw Error('result count')
return seen.size}))
await p.goto('file://'+__dirname+'/rider.html')
console.log('Rider frames',await p.evaluate(async()=>{
let seen=new Set()
for(let version of ['rider59','rider60','rider36','rider37','rider38','rider41','rider43','rider44']){let select=document.getElementById('version');select.value=version;select.onchange();
for(let b of document.querySelectorAll('button')){
b.click();let img=document.querySelector('img');await img.decode()
if(img.naturalWidth!==1152||img.naturalHeight!==720)throw Error('rider size')
seen.add(img.src)}
}if(seen.size!==72)throw Error('rider count')
return seen.size}))
await p.goto('file://'+__dirname+'/livefight.html')
console.log('Simulation frames',await p.evaluate(async()=>{
let seen=new Set()
for(let version of ['livefight61','livefight60','livefight58','livefight56','livefight55','livefight54','livefight53','livefight52']){
let select=document.getElementById('version');select.value=version;select.onchange()
for(let btn of document.querySelectorAll('button')){
btn.click();let img=document.querySelector('img');await img.decode()
if(img.naturalWidth!==1152||img.naturalHeight!==720)throw Error('match size')
seen.add(img.src)}
}let wipe=document.querySelector('#wipe');wipe.value=50;wipe.oninput()
let prior=document.querySelector('#prior');await prior.decode()
if(!prior.style.clipPath.includes('50%')||seen.size!==72)throw Error('match count or comparison')
return seen.size}))
for (let trial of [66,67,68,75,76,77,78]){await p.goto('file://'+__dirname+'/command.html?trial='+trial)
console.log('Command encounter',await p.evaluate(async()=>{
let frames=new Set()
for(let btn of document.querySelectorAll('button')){
 btn.click();let img=document.getElementById('current');await img.decode()
 if(img.naturalWidth!==1152||img.naturalHeight!==720)throw Error('command size')
 frames.add(img.src)
}
if(![...frames].every(s=>s.includes("commandfight"+new URLSearchParams(location.search).get("trial")+"/"))||frames.size!==9)throw Error('command frame count')
return frames.size}))}
await p.goto('file://'+__dirname+'/cross.html')
for(let trial of ['79','80','81','82','83','96','97','99','100','105','107']){
 await p.locator('#trials button[value="'+trial+'"]').click();
 console.log("Perspective comparison",trial,await p.evaluate(async()=>{
 let seen=new Set()
 for(let role of document.querySelectorAll('#roles button')){
  role.click()
  for(let time of document.querySelectorAll('#frames button')){
   time.click()
   for(let img of document.images){
    await img.decode()
    if(img.naturalWidth!==1152||img.naturalHeight!==720) throw Error("image size")
    seen.add(img.src)
   }
   if(!document.images[0].src.endsWith(role.value+time.value+'.png'))throw Error("wrong focus")
  }
 }
 if(seen.size!==9||![...seen].every(x=>x.includes("crossview"+document.querySelector("#trials [aria-pressed=true]").value+"/")))throw Error("crossview count")
 return seen.size
}))
}
await p.goto('file://'+__dirname+'/summit.html')
console.log('Summit',await p.evaluate(async()=>{
 let seen=new Set(), choice=document.querySelector('select')
 for (let option of choice.options){
  choice.value=option.value;choice.dispatchEvent(new Event('change'))
  for(let button of document.querySelectorAll('button')){
   button.click()
   for(let img of document.images){
    await img.decode()
    if(img.naturalWidth!==1152||img.naturalHeight!==720||!img.src.endsWith('/'+button.value+'.png'))throw Error('summit capture')
    seen.add(img.src)
   }
   if(!document.getElementById('after').src.includes('grade'+option.value+'/'))throw Error('wrong iteration')
  }
 }
 let range=document.querySelector('input');range.value=33;range.dispatchEvent(new Event('input'))
 if(seen.size!==42||document.getElementById('rule').style.left!=='33%')throw Error('summit slider')
 return seen.size
}))
await p.goto('file://'+__dirname+'/zoom.html')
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
await p.goto('file://'+__dirname+'/impact.html')
console.log('Impact',await p.evaluate(async()=>{
let seen=new Set()
for(let btn of document.querySelectorAll('button')){
btn.click()
for(let img of document.images){await img.decode();if(img.naturalWidth!==1152||!img.src.includes('/'+btn.value))throw Error('camera scene');seen.add(img.src)}
}
let range=document.querySelector('input');range.value=17;range.dispatchEvent(new Event('input'))
if(seen.size!==6||document.getElementById('rule').style.left!=='17%')throw Error('camera comparison')
return seen.size
}))
await p.goto('file://'+__dirname+'/spark.html')
console.log('Sparks',await p.evaluate(async()=>{
let seen=new Set()
for(let btn of document.querySelectorAll('button')){
btn.click()
for(let img of document.images){await img.decode();if(img.naturalWidth!==1152||!img.src.includes('/'+btn.value))throw Error('camera scene');seen.add(img.src)}
}
let range=document.querySelector('input');range.value=17;range.dispatchEvent(new Event('input'))
if(seen.size!==6||document.getElementById('rule').style.left!=='17%')throw Error('camera comparison')
return seen.size
}))
await p.goto('file://'+__dirname+'/flash.html')
console.log('Flash',await p.evaluate(async()=>{
let seen=new Set()
for(let btn of document.querySelectorAll('button')){
btn.click()
for(let img of document.images){await img.decode();if(img.naturalWidth!==1152||!img.src.includes('/'+btn.value))throw Error('camera scene');seen.add(img.src)}
}
let range=document.querySelector('input');range.value=17;range.dispatchEvent(new Event('input'))
if(seen.size!==6||document.getElementById('rule').style.left!=='17%')throw Error('camera comparison')
return seen.size
}))
await p.goto('file://'+__dirname+'/homes.html')
console.log('Homes',await p.evaluate(async()=>{
let seen=new Set()
for(let btn of document.querySelectorAll('button')){
btn.click()
for(let img of document.images){await img.decode();if(img.naturalWidth!==1152||!img.src.endsWith(btn.value+'.png'))throw Error('camera scene');seen.add(img.src)}
}
let range=document.querySelector('input');range.value=17;range.dispatchEvent(new Event('input'))
if(seen.size!==6||document.getElementById('rule').style.left!=='17%')throw Error('camera comparison')
return seen.size
}))
await p.goto('file://'+__dirname+'/site.html')
console.log('Site',await p.evaluate(async()=>{
let seen=new Set()
for(let btn of document.querySelectorAll('button')){
btn.click()
for(let img of document.images){await img.decode();if(img.naturalWidth!==1152||!img.src.endsWith(btn.value+'.png'))throw Error('camera scene');seen.add(img.src)}
}
let range=document.querySelector('input');range.value=17;range.dispatchEvent(new Event('input'))
if(seen.size!==6||document.getElementById('rule').style.left!=='17%')throw Error('camera comparison')
return seen.size
}))
await p.goto('file://'+__dirname+'/frame.html')
console.log('Roof',await p.evaluate(async()=>{
let seen=new Set()
for(let btn of document.querySelectorAll('button')){
btn.click()
for(let img of document.images){await img.decode();if(img.naturalWidth!==1152||!img.src.endsWith(btn.value+'.png'))throw Error('camera scene');seen.add(img.src)}
}
let range=document.querySelector('input');range.value=17;range.dispatchEvent(new Event('input'))
if(seen.size!==6||document.getElementById('rule').style.left!=='17%')throw Error('camera comparison')
return seen.size
}))
await p.goto('file://'+__dirname+'/ranks.html')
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
if(seen.size!==54||document.getElementById('rule').style.left!=='34%')throw Error('squad slider')
return seen.size
}))
}finally{await b.close()}})()
