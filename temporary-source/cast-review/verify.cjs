const {chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
(async()=>{const b=await chromium.launch({channel:'chrome',headless:true});try{
const p=await b.newPage();await p.goto('file://'+process.cwd()+'/.tmp/cast-review/index.html');
console.log(await p.evaluate(async()=>{let n=0;const s=document.querySelector('select');for(const opt of s.options){s.value=opt.value;s.onchange();for(const button of document.querySelectorAll('button')){button.click();for(const img of document.images){await img.decode();if(img.naturalWidth!=640||!img.src.endsWith(s.value+button.dataset.view+'.png'))throw Error(img.src);n++}}}return n}))}finally{await b.close()}})()
