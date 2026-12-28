const {chromium}=require('/Users/nicco/work/singulate-poc/node_modules/.pnpm/playwright-core@1.65.1/node_modules/playwright-core');
const {pathToFileURL}=require('node:url')
;(async()=>{
 const b=await chromium.launch({channel:'chrome',headless:true})
 try {
 const p=await b.newPage()
 await p.goto(pathToFileURL(process.cwd()+'/art/cast/index.html').href)
 for(const group of await p.locator('nav button').all()){
  await group.click()
  await p.evaluate(()=>Promise.all([...document.images].map(i=>i.decode())))
  await p.click('#before')
  await p.locator("input").press('Home')
  await p.locator('input').press('ArrowRight')
  if(await p.locator('input').inputValue()!='1') throw Error('keyboard')
  await p.click('#after')
  const r=await p.locator('figure').boundingBox()
  await p.mouse.click(r.x+r.width/2,r.y+r.height/2)
  if(!await p.locator('#edge').isVisible())throw Error('slider')
  console.log(await group.textContent(),await p.locator('input').inputValue())
 }
 } finally {await b.close()}
})()
