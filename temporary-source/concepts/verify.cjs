const {chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
(async()=>{let b=await chromium.launch({channel:'chrome',headless:true});try{
const p=await b.newPage({viewport:{width:1400,height:1000}});
p.on('pageerror',console.error);p.on('requestfailed',x=>console.log(x.url().slice(0,80)));
await p.goto('file://'+process.cwd()+'/art/interface/concepts/index.html');
await p.evaluate(()=>document.fonts.ready)
for(let i=0;i<10;i++){
await p.evaluate(i=>show(i,0,false),i)
for(let j of [0,1,2,3]){
await p.locator('.choices button').nth(j).click()
await p.locator('.play').click()
let a=await p.evaluate(([i,j])=>{
if(i!==n||j!==r||!h)throw Error('selection')
const boxes=[...document.querySelectorAll('#stage .pane')].filter(e=>e.clientWidth<1250)
let errors=[]
for(let e of boxes)for(let f of boxes.slice(boxes.indexOf(e)+1)){
let x=e.getBoundingClientRect(),y=f.getBoundingClientRect()
if(Math.min(x.right,y.right)-Math.max(x.left,y.left)>1&&Math.min(x.bottom,y.bottom)-Math.max(x.top,y.top)>1) errors.push([e.className,f.className])}
return errors},[i,j]);if(a.length)console.log(i,j,a)
if(j===[0,3,1,2,3,3,2,2,1,0][i])await p.locator('#stage').screenshot({path:'.tmp/concepts/'+i+'1.jpg',quality:93})
await p.keyboard.press('Space')
}
}
}finally{await b.close()}})()
