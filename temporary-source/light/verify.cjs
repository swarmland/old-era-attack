const fs=require('fs')
const code=fs.readFileSync('index.html','utf8').split('<script>')[1].split('</script>')[0]
const nodes={},buttons=[]
const document={
 querySelector(id){return nodes[id]??={value:'base',options:[{}],style:{setProperty(){}},append(el){buttons.push(el)}}},
 querySelectorAll(sel){return sel==='button'?buttons:[]},
 createElement(){return {dataset:{},setAttribute(){}}}
}
eval(code)
let total=0
for(const b of buttons)for(const mode of ['base','potato','only']){
 nodes['#mode'].value=mode
 b.onclick()
 nodes.input.oninput()
 for(const id of ['#right','#left']){
   const file=nodes[id].src
   if(!fs.statSync(file).size)throw Error(file)
 }
 if(nodes.a.href!==nodes['#right'].src)throw Error("Bad link")
 total++
}
console.log(total,"gallery states verified")
