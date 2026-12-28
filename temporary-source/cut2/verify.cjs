const {chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
(async()=>{const b=await chromium.launch({channel:'chrome',headless:true,args:['--mute-audio']});try{
const p=await b.newPage();
for(const name of ['/Users/nicco/.codex/visualizations/2026/12/14/01a276e5-b6d8-7680-88e3-f2ca75988134/old-era-attack-gameplay.html',process.cwd()+'/recordings/promo/Old-Era-Attack-RTS-FPS-MOBA.html']){
await p.goto('file://'+name);console.log(await p.evaluate(async()=>{const v=document.querySelector('video');v.muted=true;await v.play();let samples=[];for(let t of [1,18,37,52,67,74]){const btn=Array.from(document.querySelectorAll('button')).find(el=>el.textContent==='Oasis');if(t===52&&btn)btn.click();else v.currentTime=t;await new Promise(r=>setTimeout(r,390));samples.push([v.currentTime,v.webkitAudioDecodedByteCount,v.playbackRate])}return [v.duration,v.videoWidth,samples]}))}
}finally{await b.close()}})()
