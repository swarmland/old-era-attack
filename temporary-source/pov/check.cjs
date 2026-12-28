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
 const sample=process.argv[2]?42:2198
 await send('Page.navigate',{url:'file://'+root+'/index.html#p=4&t='+sample})
 await delay(500)
 await expect('typeof media!=="undefined"&&media[4].readyState>=2&&Math.abs(time()-'+sample+')<.15')
 await run('start()')
 await expect('time()>'+ (sample+.4))
 for(const i of [5,6,7,0,1,2,3,4]){
  const t=await run('time()')
  await run('show('+i+')')
  await expect('time()>'+ (t+.25)+'&&time()<'+(t+6)+'&&!media[slot].paused')
  console.log(await run('[label(slot),time(),media[slot].duration,media[slot].videoWidth,media[slot].webkitAudioDecodedByteCount]'))
 }
 await run('show(4,true,'+sample+')')
 await expect('active().every(v=>v.currentTime>'+(sample+1)+'&&!v.paused&&Math.abs(v.currentTime-time())<.17)')
 await run('pause()')
 console.log(await run('active().map(v=>v.currentTime)'))
 fs.writeFileSync('viewer.jpg',Buffer.from((await send('Page.captureScreenshot',{format:'jpeg',quality:88,captureBeyondViewport:true})).data,'base64'))
 if(!process.argv[2]){
  for(let i=0;i<8;i++){
   await run('show('+i+',false,3048.5);start()')
   await expect('time()>3048.75&&media[slot].readyState>=2')
   await run('pause()')
   console.log('victory',await run('label(slot)'))
  }
 }
 console.log('PASS')
}
const timer=setTimeout(()=>{chrome.kill();process.exit(2)},100000)
check().catch(e=>{console.error(e);process.exitCode=1}).finally(()=>{clearTimeout(timer);send('Browser.close')})
