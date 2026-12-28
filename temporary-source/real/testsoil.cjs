const {chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
(async()=>{const b=await chromium.launch({channel:'chrome',headless:true,args:['--mute-audio','--disable-background-networking']})
try{
 const p=await b.newPage()
 p.on('pageerror',e=>console.log(e))
 await p.goto('file://'+__dirname+'/soil.html')
 console.log(await p.evaluate(async()=>{
 let paths=new Set()
 const trials=document.querySelector('select')
 for(let opt of trials.options){
 trials.value=opt.value
 trials.dispatchEvent(new Event('change'))
 for(let c of document.querySelectorAll('#cases button'))for(let v of document.querySelectorAll('#views button'))for(let t of document.querySelectorAll('#times button')){
 c.click();v.click();t.click()
 for(let im of document.images){await im.decode();paths.add(im.src);if(im.naturalWidth!==1152)throw Error(im.src)}
 }
 }
 if(paths.size!==133)throw Error('frames '+paths.size)
 return [paths.size,'images decoded']
 }))

 await p.goto('file://'+__dirname+'/lifesoil.html')
 console.log(await p.evaluate(async()=>{
 let paths=new Set()
 for(let v of document.querySelectorAll('#views button'))for(let t of document.querySelectorAll('#times button')){
 v.click();t.click()
 for(let im of document.images){await im.decode();paths.add(im.src);if(im.naturalWidth!==1152)throw Error(im.src)}
 }
 if(paths.size!==20)throw Error('recovery '+paths.size)
 return [paths.size,'recovery frames']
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
 await p.goto('file://'+__dirname+'/soil.html')
 for(let w of [390,1280]){
 await p.setViewportSize({width:w,height:850})
 console.log(w,await p.evaluate(()=>document.documentElement.scrollWidth))
 }
}finally{await b.close()}})()
