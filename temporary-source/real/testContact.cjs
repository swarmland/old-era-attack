const {chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
(async()=>{const b=await chromium.launch({channel:'chrome',headless:true,args:['--mute-audio','--disable-background-networking']})
try{
 const p=await b.newPage()
 const errors=[]
 p.on('pageerror',e=>errors.push(String(e)))
 for(let [file,count] of [['inclineContact',18],['saddlesContact',12],['sparContact',126],['index',16]]){
 await p.goto('file://'+__dirname+'/'+file+'.html')
 let total=await p.evaluate(async()=>{
 let set=new Set()
 async function loadImages(){for(let im of document.images){
 await im.decode()
 if(im.naturalWidth!==1152||im.naturalHeight!==720)throw Error(im.src)
 set.add(im.src)
 }}
 if(document.querySelector('#version')){
 for(let v of [...document.querySelectorAll('#views button'),null]){
 if(v)v.click()
 for(let t of document.querySelectorAll('#times button')){
 t.click()
 let choice=document.querySelector('#version')
 for(let o of choice.options){choice.value=o.value;choice.dispatchEvent(new Event('change'));await loadImages()}
 }}
 }else if(document.querySelector('#baseline')){
 for(let t of document.querySelectorAll('nav button')){t.click();await loadImages()}
 }else await loadImages()
 return set.size
 })
 if(file==='sparContact'){
  await p.click('#times button[value=contact]')
  await p.click('#play')
  await p.waitForSelector('#times button[value=ready][aria-pressed=true]',{timeout:7500})
  console.log('Playback reached final pose')
 }
 if(total!=count || errors.length)throw Error(file+' '+total+' '+errors)
 for(let w of [390,1280]){await p.setViewportSize({width:w,height:850});let width=await p.evaluate(()=>document.documentElement.scrollWidth);if(width>w)throw Error(file+' overflow '+width)}
 console.log(file,total,'verified at 390 and 1280')
 }
}finally{await b.close()}})()
