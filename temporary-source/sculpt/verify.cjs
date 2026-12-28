const {spawn}=require('node:child_process'),fs=require('node:fs'),path=require('node:path')
const root=path.resolve(process.argv[2]||'../../recordings/vale-5048')
const chrome=spawn('/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',['--headless','--no-first-run','--no-default-browser-check','--disable-background-networking','--disable-sync','--disable-extensions','--remote-debugging-pipe','--autoplay-policy=no-user-gesture-required','--user-data-dir='+path.resolve('test-profile'),'--window-size=1440,1050','about:blank'],{stdio:['ignore','ignore','inherit','pipe','pipe']})
let id=0,sessionId,queue={},buf=''
chrome.stdio[4].on('data',b=>{
 buf+=b.toString()
 while(buf.includes('\0')){
 const i=buf.indexOf('\0'), obj=JSON.parse(buf.slice(0,i));buf=buf.slice(i+1)
 if(queue[obj.id])queue[obj.id](obj.result||obj.error)
 }
})
function send(method,params={}){return new Promise(r=>{queue[++id]=r;chrome.stdio[3].write(JSON.stringify({method,params,sessionId,id})+'\0')})}
async function run(expression){let o=await send('Runtime.evaluate',{expression,returnByValue:true,awaitPromise:true});if(o.exceptionDetails)throw Error(JSON.stringify(o.exceptionDetails));return o.result.value}
const delay=ms=>new Promise(r=>setTimeout(r,ms))
async function expect(test){
 for(let i=0;i<120;i++){if(await run(test))return; await delay(100)}
 throw Error(test+' '+JSON.stringify(await run('media.map(v=>[v.currentTime,v.readyState,v.error?.message])')))
}
async function check(){
 const {targetId}=await send('Target.createTarget',{url:'about:blank'})
 sessionId=(await send('Target.attachToTarget',{targetId,flatten:true})).sessionId
 await send('Page.enable')
 await send('Page.navigate',{url:'file://'+root+'/characters.mp4'})
 await delay(500)
 await expect('document.querySelector("video")?.readyState>=2')
 await run('var clip=document.querySelector("video");clip.play()')
 await expect('clip.currentTime>.45')
 await run('clip.currentTime=15.5')
 await expect('clip.currentTime>16&&clip.readyState>=2')
 console.log(await run('[clip.currentTime,clip.duration,clip.videoWidth,clip.playbackRate,clip.webkitAudioDecodedByteCount]'))
 await send('Page.navigate',{url:'file://'+root+'/index.html'})
 await delay(400)
 for(let i=0;i<4;i++){
  await run("document.querySelectorAll('nav button')["+i+"].click();split(50)")
  await expect("Array.from(document.images).every(x=>x.complete&&x.naturalWidth>0)")
  console.log(await run("[document.images[0].src.split('/').pop(),document.querySelector('figure').offsetWidth,document.querySelector('figure').offsetHeight]"))
 }
 console.log('PASS')
}
const timer=setTimeout(()=>{chrome.kill();process.exit(2)},100000)
check().catch(e=>{console.error(e);process.exitCode=1}).finally(()=>{clearTimeout(timer);send('Browser.close')})
