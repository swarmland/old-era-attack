const {chromium}=require('/Users/nicco/work/singulate-poc/node_modules/.pnpm/playwright-core@1.65.1/node_modules/playwright-core');
const {pathToFileURL}=require('node:url');
(async()=>{
 const b=await chromium.launch({channel:'chrome',headless:true});
 try {
 const p=await b.newPage();
 await p.goto(pathToFileURL(process.argv[2]).href+"#elder");
 for(const grade of ['before','low']){
 await p.selectOption('select',grade)
 for(const button of await p.locator('nav button').all()){
 await button.click()
 await p.waitForFunction(()=>location.hash.slice(1)===document.querySelector('[aria-pressed=true]').dataset.scene)
 await p.evaluate(async()=>{for(const img of document.images){
 await img.decode()
 if(img.naturalWidth!==1152 || img.naturalHeight!==720) throw Error(img.src)
 }})
 }}
 await p.locator('input').press('End')
 console.log(await p.evaluate(()=>[document.querySelector('figure').style.getPropertyValue('--split'),document.querySelectorAll('button').length]))
 }finally{await b.close()}
})()
