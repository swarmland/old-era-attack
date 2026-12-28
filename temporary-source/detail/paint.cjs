const {chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
(async()=>{const b=await chromium.launch({channel:'chrome',headless:true});try{
const p=await b.newPage({viewport:{width:1440,height:900}})
await p.goto('file://'+__dirname+'/canvas.html')
await p.evaluate(pics=>window.pics=pics,Object.fromEntries(require('fs').readdirSync(__dirname).filter(v=>/^tex.*png$/.test(v)).map(i=>[i,'data:image/png;base64,'+require('fs').readFileSync(__dirname+'/'+i,'base64')])))
for(let f of process.argv.slice(2)){
await p.evaluate(async ([rows,pics,bg])=>{
const c=document.querySelector('canvas').getContext('2d')
const load=async url=>{const im=new Image();im.src=window.pics[url]||url;await im.decode();return im}
for(let [id,path] of Object.entries({body:'BarlowMedium',bold:'BarlowSemiBold',title:'Alegreya',display:'Cinzel'})){
let f=new FontFace(id+'Font','url(../../ui/fonts/'+path+'.ttf)');await f.load();document.fonts.add(f)}
let cache=window.cache||(window.cache={});async function img(t,color){
if(!cache[t])cache[t]=await load(t)
if(color.slice(1,7)==='ffffff')return cache[t]
if(cache[t+color])return cache[t+color]
let im=cache[t],a=document.createElement('canvas');a.width=im.width;a.height=im.height;let d=a.getContext('2d');d.drawImage(im,0,0)
let src=d.getImageData(0,0,a.width,a.height),f=color.slice(1).match(/../g).map(v=>parseInt(v,16)/255)
for(let i=0;i<src.data.length;i++)src.data[i]*=f[i%4]
d.putImageData(src,0,0);return cache[t+color]=a}
function path(v){c.beginPath();for(let p of v)c.lineTo(...p)}
function ink(color,fill,width){c.lineWidth=width;c.fillStyle=c.strokeStyle=color;fill?c.fill():c.stroke()}
function box(v){let x=v.map(p=>p[0]),y=v.map(p=>p[1]);return [Math.min(...x),Math.min(...y),Math.max(...x)-Math.min(...x),Math.max(...y)-Math.min(...y)]}
c.drawImage(await load(bg),0,0,1440,900)
for(let [op,a,b,d,e,f,g] of rows){
switch(op){
case 'rect':c.beginPath();c.rect(...a);ink(b,d,e);break
case 'grad':let [x,y,w,h]=box(a);let gr=c.createLinearGradient(x,y,x+(e?w:0),y+(e?0:h));gr.addColorStop(0,b);gr.addColorStop(1,d);c.fillStyle=gr;c.fillRect(x,y,w,h);break
case 'text':c.fillStyle=e;c.font=(['display','title'].includes(f)?'650 ':'')+d+'px '+f+'Font';c.fillText(b,...a);break
case 'transform':c.resetTransform();c.translate(...a);c.rotate(b);c.scale(...d);break
case 'image':c.globalAlpha=parseInt(e.slice(7),16)/255;c.drawImage(await img(a,e.slice(0,7)+'ff'),...d,...b);c.globalAlpha=1;break
case 'poly':path(a);if(!e)ink(b,true,1);else{c.save();c.clip();let im=await img(e,b);c.drawImage(im,...box(d.map(([x,y])=>[x*im.width,y*im.height])),...box(a));c.restore()}break
case 'dash':c.setLineDash([e,e]);path(a);ink(b,false,d);c.setLineDash([]);break
case 'line':path(a);ink(b,false,d);break
case 'circle':c.beginPath();c.arc(...a,b,0,2*Math.PI);ink(d,e,f);break
case 'arc':c.beginPath();c.arc(...a,b,d,e);ink(f,false,g);break
}}
},[require('./'+f+'.json'),{} ,/hall|choice/.test(f)?'../../art/realism/citadel.png':'../../ui/view'+(f[1]||'0')+'.webp'])
await p.screenshot({path:'.tmp/detail/'+f+'.png'})}
}finally{await b.close()}})()
