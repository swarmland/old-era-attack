const fs=require('fs'),path=require('path'),{chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const files=fs.readdirSync('.').filter(f=>/\.(gd|gdshader|gdshaderinc|tscn|json|godot)$/.test(f)&&!f.startsWith("test")&&!f.startsWith("."));
files.push(".godot/global_script_class_cache.cfg")
for(let dir of ['art/champions','art/wardrobe','art/armory','art/surfaces','sfx','music','ui']) for(let f of fs.readdirSync(dir,{recursive:true})) if(/\.(shade|glb|lod|bin|jpg|png|webp|ogg|wav|ttf|otf|exr|hdr|res|tres|dat)$/i.test(f))files.push(dir+'/'+f);
files.push("review.tscn")
let target=__dirname+'/'+process.argv[2];fs.mkdirSync(target,{recursive:true});
(async()=>{let b=await chromium.launch({channel:'chrome',headless:true,args:['--no-proxy-server','--mute-audio','--disable-background-networking','--enable-unsafe-swiftshader','--use-angle=swiftshader','--disable-gpu-watchdog']});
try{
let p=await b.newPage({viewport:{width:1152,height:720}});p.on('console',m=>console.log(m.text().slice(0,460)));p.on('pageerror',e=>console.log('JS',e.message));p.on('crash',()=>console.log('CRASH'));
await p.route('**/*',route=>{let key=decodeURIComponent(new URL(route.request().url()).pathname.slice(1)); if(!key)return route.fulfill({contentType:'text/html',body:'<style>*{margin:0}</style><canvas id="canvas" width=1152 height=720></canvas><script src="godot.js"></script>'});
if(key==='project.godot')return route.fulfill({body:fs.readFileSync('project.godot','utf8').replace('main.tscn','review.tscn')});
if(key==='review.tscn')return route.fulfill({body:fs.readFileSync('main.tscn','utf8').replace('game.gd','render_review.gd')});
if(process.argv[2].endsWith('202') && ['lingering.gdshader','impacts.gd','meadow.gdshader'].includes(key))return route.fulfill({path:__dirname+'/before203/'+key});
let f=files.includes(key)?key:__dirname+'/live/'+path.basename(key);
if(key==='render_review.gd'&&process.argv[2].startsWith('smoke'))return route.fulfill({body:'extends Node3D\nfunc _ready():\n print("SUCCESS")\n get_tree().quit()'});if(key==='render_review.gd')f=__dirname+(process.argv[2].startsWith('incline')?'/incline.gd':process.argv[2].startsWith('ash')?'/ash.gd':process.argv[2]==='crossview82'?'/wide82.gd':process.argv[2].startsWith('crossview')?'/impact129.gd':process.argv[2].startsWith('outcomes')?'/outcomes.gd':process.argv[2].startsWith('finale')?'/finale.gd':process.argv[2].startsWith('lod')?'/lod.gd':process.argv[2].startsWith('shadow')?'/shadow.gd':['commandfight68','commandfight75','commandfight76','commandfight77','commandfight78'].includes(process.argv[2])?'/kicks.gd':process.argv[2]==='commandfight67'?'/dispatch.gd':process.argv[2].startsWith('commandfight')?'/commandfight.gd':process.argv[2].startsWith('livefight')?'/livefight.gd':process.argv[2]==='rider59'?'/flat.gd':process.argv[2].startsWith('rider')?'/rider.gd':process.argv[2].startsWith('walk')?'/walk.gd':process.argv[2].startsWith('labels')?'/label.gd':process.argv[2].startsWith('hill')?'/hill.gd':process.argv[2].startsWith('sequence')?'/sequence.gd':'/view.gd');
if(key==='render_review.gd')f=__dirname+'/column.gd';
if(process.argv[2]==='column316'){
 if(key.endsWith('.lod'))f=__dirname+'/mount316/'+path.basename(key)
 else if(['formation.gd','champion.gd','champion.gdshader','cast_shading.gd'].includes(key))f=__dirname+'/final316/'+key
}
if(process.argv[2]==='incline230' && fs.existsSync(__dirname+'/before231/'+key))f=__dirname+'/before231/'+key;if(!fs.existsSync(f))return route.abort();
return route.fulfill({path:f,contentType:key.endsWith('.wasm')?'application/wasm':key.endsWith('.js')?'text/javascript':'application/octet-stream'})});
await p.exposeFunction('shot',(key,s)=>{console.log('SHOT',key);fs.writeFileSync(target+'/'+key+'.png',Buffer.from(s.split(',')[1],'base64'))});
await p.goto('http://localhost/');
await p.evaluate(async files=>{
window.done=false;window.snap=(name,data)=>shot(name,"png,"+data).then(()=>{if(name==="ending")window.done=true});
let e=window.game=new Engine({canvas:document.querySelector('canvas'),canvasResizePolicy:0,executable:'godot',persistentPaths:[],onExit:()=>window.done=true});
await e.init('godot');console.log('init');
for(let key of files){let buf=await (await fetch('/'+key)).arrayBuffer();e.copyToFS('/'+key,buf);}
console.log('copied',files.length);await e.start({args:['--audio-driver','Dummy','--','ultra','route']})},process.argv[2].startsWith('smoke')?files.filter(k=>!k.includes('/')&&k!=='kit.json'):files);
await p.waitForFunction(()=>window.done,null,{timeout:480000});
}finally{await b.close()}})().catch(e=>{console.error(e);process.exitCode=1})
