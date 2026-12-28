const {chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
(async()=>{let b=await chromium.launch({channel:'chrome',headless:true,args:['--mute-audio','--disable-background-networking']});try{
let p=await b.newPage()
await p.goto('file://'+__dirname+'/orders135.html')
console.log('Encounter',await p.evaluate(async()=>{
 let seen=new Set(), choice=document.querySelector('select')
 for(let opt of choice.options){
  choice.value=opt.value;choice.dispatchEvent(new Event("change"))
  for(let btn of document.querySelectorAll('button')){
   btn.click()
   for(let img of document.images){
    await img.decode()
    let path='/crossview'+(img.id==='before'?'134':'135')+'/'+btn.value+opt.value+'.png'
    if(img.naturalWidth!==1152||img.naturalHeight!==720||!img.src.endsWith(path))throw Error(path+' vs '+img.src)
    seen.add(img.src)
   }
  }
 }
 let slider=document.querySelector("input")
 slider.value=62;slider.dispatchEvent(new Event('input'))
 if(document.querySelector('#rule').style.left!=='62%'||seen.size!==8)throw Error('slider or count')
 return seen.size
}))
}finally{await b.close()}})()
