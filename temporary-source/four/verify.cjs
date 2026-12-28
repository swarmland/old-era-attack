const {chromium}=require('/Users/nicco/work/singulate-poc/node_modules/.pnpm/playwright-core@1.65.1/node_modules/playwright-core');
const {pathToFileURL}=require('node:url');
(async()=>{
 const b=await chromium.launch({channel:'chrome',headless:true,args:['--autoplay-policy=no-user-gesture-required']});
 try{
 const p=await b.newPage();
 await p.goto(pathToFileURL(process.argv[2]).href);
 const v=p.locator('video');
 await v.evaluate(async video=>{video.muted=true;await video.play()});
 await p.waitForFunction(()=>document.querySelector('video').currentTime>.4);
 console.log(await v.evaluate(async video=>{
 for(const t of [1,9.9,10,15,20,26,31,36,video.duration-.7]){
 await new Promise(resolve=>{video.onseeked=resolve; video.currentTime=t})
 }
 return [video.duration,video.videoWidth,video.videoHeight,video.playbackRate,video.webkitAudioDecodedByteCount]
 }));
 await p.waitForFunction(()=>document.querySelector('video').ended);
 console.log("Playback completed")
 }finally{await b.close()}
})()
