const {chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
(async()=>{const b=await chromium.launch({channel:'chrome',headless:true,args:['--mute-audio']});try{
const page=await b.newPage();
await page.goto('file://'+process.cwd()+'/recordings/promo/Old-Era-Attack-Player-POV.html');
console.log(await page.evaluate(async()=>{const v=document.querySelector('video');v.muted=true;await v.play();let samples=[];for(const button of document.querySelectorAll('button')){button.click();await new Promise(r=>setTimeout(r,420));samples.push([button.textContent,v.currentTime,v.webkitAudioDecodedByteCount,v.playbackRate])}return [v.duration,v.videoWidth,v.videoHeight,document.querySelector('#save').href===v.src,samples]}))
}finally{await b.close()}})()
