const {chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const path=require('node:path');
const fs=require('node:fs');
const player='Old-Era-Attack-Demo.html';
const dir=path.join(process.cwd(),'recordings','promo');
(async()=>{const b=await chromium.launch({channel:'chrome',headless:true,args:['--mute-audio']});try{
for(const copy of [false,true]){
const page=await b.newPage({viewport:copy?{width:390,height:844}:{width:1440,height:990}});
const file=copy?path.join(__dirname,'portable.html'):path.join(dir,player);
if(copy)fs.copyFileSync(path.join(dir,player),file);
await page.goto('file://'+file);
await page.waitForFunction(()=>document.querySelector('video').readyState>=2);
const results=await page.evaluate(async()=>{const v=document.querySelector('video');v.muted=true;await v.play();let samples=[];for(const button of document.querySelectorAll('button')){button.click();await new Promise(r=>setTimeout(r,460));samples.push([button.textContent,v.currentTime,v.webkitAudioDecodedByteCount,v.playbackRate,button.getAttribute('aria-current')])}return [v.duration,v.videoWidth,v.videoHeight,document.querySelector('#save').href===v.src,document.body.scrollWidth<=innerWidth,samples]});
console.log(results);
if(results[1]!== (copy?1280:1920)||Math.abs(results[0]-72.2)>.033||!results[3]||!results[4]||results[5].some((s,i)=>s[1]<=[0,15,21,24,35,47,56,67][i]||s[2]<=0||s[3]!==1||s[4]!=='true'))throw Error("playback mismatch");
await page.close();
}
}finally{await b.close()}})()
