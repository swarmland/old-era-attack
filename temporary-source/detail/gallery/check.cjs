const {chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright')
;(async()=>{let b=await chromium.launch({channel:'chrome',headless:true})
try{
let p=await b.newPage()
await p.goto('file://'+__dirname+'/Old-Era-Attack-UI.html')
for(let i=0;i<11;i++){
await p.locator('section:visible img').evaluate(el=>el.decode())
console.log(await p.locator('section:visible h1').innerText())
await p.keyboard.press('ArrowRight')}
console.log('wrap',await p.locator('section:visible h1').innerText())
}finally{await b.close()}})()
