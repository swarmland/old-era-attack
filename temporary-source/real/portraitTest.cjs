const {chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
(async()=>{const b=await chromium.launch({channel:'chrome',headless:true,args:['--mute-audio','--disable-background-networking']})
try{
 const p=await b.newPage()
 const errors=[]
 p.on('pageerror',e=>errors.push(String(e)))
 await p.setViewportSize({width:1320,height:1080})
 await p.goto('file://'+__dirname+'/honorees.html')
 await p.evaluate(async()=>{if(document.images.length!==14)throw Error('missing choices');for(let img of document.images)await img.decode()})
 await p.screenshot({path:__dirname+'/portraits.png',fullPage:true})
 if(errors.length)throw Error(errors)
}finally{await b.close()}})()
