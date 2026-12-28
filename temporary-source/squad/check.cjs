const {spawn}=require('node:child_process'),fs=require('node:fs'),path=require('node:path')
const root=path.resolve(process.argv[2]||'../../recordings/squad')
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
 throw Error(test+' '+JSON.stringify(await run('document.title')))
}
async function check(){
 const {targetId}=await send('Target.createTarget',{url:'about:blank'})
 sessionId=(await send('Target.attachToTarget',{targetId,flatten:true})).sessionId
 await send('Page.enable')
 await send('Page.navigate',{url:'file://'+root+'/index.html'})
 await delay(700)
 await expect('typeof film!=="undefined"&&film.readyState>=1&&film.duration>2853')
 console.log(await run('[document.title,film.duration,film.videoWidth,film.videoHeight,orders.length,stats.length,el("role").textContent]'))
 await run('film.play()')
 await expect('film.currentTime>.4')
 await run('el("next").click()')
 await expect('film.currentTime>240.1&&el("stamp").textContent==="04:00"')
 await run('el("back").click()')
 await expect('film.currentTime<4&&el("stamp").textContent==="00:00"')
 for(const i of [2,5,7,9]){
  await run('el("chapters").children['+i+'].click()')
  await expect('!film.seeking&&film.readyState>=2')
  await delay(500)
  console.log(await run('[film.currentTime,film.webkitAudioDecodedByteCount,film.webkitDecodedFrameCount,el("role").textContent,el("stamp").textContent]'))
  if(i===5)fs.writeFileSync('viewer.jpg',Buffer.from((await send('Page.captureScreenshot',{format:'jpeg',quality:88})).data,'base64'))
 }
 await run('jump(2854)')
 await expect('film.currentTime>2854.35&&!film.paused&&film.readyState>=2&&film.webkitAudioDecodedByteCount>0')
 console.log("PASS")
}
const timer=setTimeout(()=>{chrome.kill();process.exit(2)},100000)
check().catch(e=>{console.error(e);process.exitCode=1}).finally(()=>{clearTimeout(timer);send('Browser.close')})
