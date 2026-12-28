const { chromium } = require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
(async()=>{
 const browser=await chromium.launch({channel:"chrome",headless:true});
 try {
 const page=await browser.newPage();
 await page.goto("file://"+process.cwd()+"/.tmp/polish/index.html");
 console.log(await page.evaluate(async()=>{
 const links=new Set();
 for(const button of document.querySelectorAll('nav button')){
 button.click();
 for(const which of [updated,old]){
 if(which.disabled)continue;
 which.click();
 await view.decode();
 if(view.naturalWidth!=1280)throw Error(view.src);
 links.add(view.src)
 }
 }
 return links.size;
 }));
 }finally{await browser.close()}
})();
