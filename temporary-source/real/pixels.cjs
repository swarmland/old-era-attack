const {chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
(async()=>{let b=await chromium.launch({channel:'chrome',headless:true,args:['--mute-audio','--allow-file-access-from-files','--disable-background-networking']});try{
let p=await b.newPage();await p.goto('file://'+__dirname+'/sequence.html')
console.log(await p.evaluate(async()=>{
let c=document.createElement('canvas');c.width=1152;c.height=720;let ctx=c.getContext('2d',{willReadFrequently:true})
async function pixels(src){let img=new Image();img.src=src;await img.decode();ctx.drawImage(img,0,0);return ctx.getImageData(0,0,1152,720).data}
let diffs={}
for(let name of ['before','hit','flight','fall','settle','smoke','char','cool','ending']){
let a=await pixels('walk35/'+name+'.png'),b=await pixels('walk38/'+name+'.png');let n=0,sum=0
for(let i=0;i<a.length;i+=4){let d=Math.max(...[0,1,2].map(j=>Math.abs(a[i+j]-b[i+j])));if(d>5)n++;sum+=d}
diffs[name]=[n,sum/(1152*720)]}return diffs}))
}finally{await b.close()}})()
