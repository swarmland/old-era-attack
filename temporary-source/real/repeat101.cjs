const {chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
(async()=>{let b=await chromium.launch({channel:'chrome',headless:true,args:['--mute-audio','--disable-background-networking']});try{
let p=await b.newPage();await p.setContent('<input type=file multiple>')
await p.locator('input').setInputFiles(['first','hero','army'].flatMap(view=>['windup','reaction','clash'].map(t=>view+t)).flatMap(key=>[100,101].map(n=>__dirname+'/crossview'+n+'/'+key+'.png')))
console.log(await p.evaluate(async()=>{
 let cv=document.createElement('canvas');cv.width=1152;cv.height=720
 let ctx=cv.getContext('2d',{willReadFrequently:true}),out=[]
 for(let key of ['first','hero','army'].flatMap(view=>['windup','reaction','clash'].map(t=>view+t))){
 let pixels=[]
 for(let n of [100,101]){
 let im=new Image();im.src=URL.createObjectURL(document.querySelector('input').files[out.length*2+n-100]);await im.decode()
 ctx.drawImage(im,0,0);pixels.push(ctx.getImageData(0,0,1152,720).data)
 }
 let sum=0,high=0
 for(let j=0;j<pixels[0].length;j+=4){
 let delta=0;for(let k=0;k<3;k++)delta+=Math.abs(pixels[0][j+k]-pixels[1][j+k])
 sum+=delta;if(delta>60)high++
 }
 out.push([key,sum/(3*1152*720),100*high/(1152*720)])
 }
 return out
}))
}finally{await b.close()}})()
