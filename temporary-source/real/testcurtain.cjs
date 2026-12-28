const {chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
(async()=>{const b=await chromium.launch({channel:'chrome',headless:true,args:['--mute-audio','--disable-background-networking']})
try{
 const p=await b.newPage()
 p.on('pageerror',e=>console.log(e))
 await p.goto('file://'+__dirname+'/curtain.html')
 for(let width of [390,1280]){
 await p.setViewportSize({width,height:850})
 console.log(width,await p.evaluate(async()=>{
 for(let im of document.images){await im.decode();if(im.naturalWidth!==1152)throw Error(im.src)}
 const range=document.querySelector('input');range.value=72;range.dispatchEvent(new Event('input'));if(document.querySelector('#rule').style.left!=='72%')throw Error('divider');return document.documentElement.scrollWidth
 }))
 }
}finally{await b.close()}})()
