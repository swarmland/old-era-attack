const {chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
(async()=>{const b=await chromium.launch({channel:'chrome',headless:true,args:['--mute-audio','--disable-background-networking']})
try{
 const p=await b.newPage()
 p.on('pageerror',e=>console.log(e))
 await p.goto('file://'+__dirname+'/yard.html')
 console.log(await p.evaluate(async()=>{
 let set=new Set()
 for(let v of document.querySelectorAll('#views button')){
 v.click()
 for(let t of document.querySelectorAll('#times button')){
 t.click()
 for(let n of [150,151,152,153,154,155]){
 let choice=document.querySelector('select')
 if(!choice.querySelector('option[value="'+n+'"]').disabled){choice.value=n;choice.dispatchEvent(new Event('change'))}
 for(let im of document.images){
 await im.decode()
 if(im.naturalWidth!==1152||im.naturalHeight!==720)throw Error(im.src)
 set.add(im.src)
 }
 }
 }
 }
 if(set.size!==36)throw Error('images '+set.size);return [set.size,'images verified']
 }))
 await p.goto('file://'+__dirname+'/index.html')
 console.log(await p.evaluate(async()=>{
 let set=new Set()
 for(let btn of document.querySelectorAll('nav button')){
 btn.click()
 for(let im of document.images){await im.decode();set.add(im.src)}
 }
 return [set.size,'broad images']
 }))
 await p.goto('file://'+__dirname+'/yard.html')
 await p.goto('file://'+__dirname+'/roof157.html')
 console.log(await p.evaluate(async()=>{
 let set=new Set()
 for(let trial of ['all','156','157']){
 const sel=document.getElementById('trial');sel.value=trial;sel.dispatchEvent(new Event('change'))
 for(let v of document.querySelectorAll('#views button')){
  v.click()
  for(let t of document.querySelectorAll('#times button')){
   t.click()
   for(let im of document.images){await im.decode();set.add(im.src)}
  }
 }
 }
 if(set.size!==54)throw Error('Stages '+set.size)
 return [set.size,'roof images']
 }))
 for(let w of [390,1280]){
 await p.setViewportSize({width:w,height:850})
 console.log(w,await p.evaluate(()=>document.documentElement.scrollWidth))
 }
}finally{await b.close()}})()
