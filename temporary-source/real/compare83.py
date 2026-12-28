from pathlib import Path
s=Path('cross79.html').read_text()
s=s.replace('<div class="controls">','''<nav id="trials" aria-label="Capture">
<button value="79">Original</button><button value="80">Mounted fall</button>
<button value="81">Nearby reactions</button><button value="82">Wider view · mid-fall</button><button value="83">Boot contact</button>
</nav><p id="note"></p>
<div class="controls">''').replace('button:hover','button:hover').replace('.gallery{display:grid','#note{margin:1rem 0 1.3rem;color:#e2cd9a}.gallery{display:grid')
s=s.replace("state={roles:", "state={trials:'83',roles:")
s=s.replace('function render(){','''function render(){
 let trial=state.trials,wide=trial==='82';
 let notes={'83':'Updated outcrops and running stride. Compare against Nearby reactions at the same camera distances and times.','79':'Original sequence before changes to falls and reactions.','80':'The rider follows the saddle as the horse rears. Watch the right edge in hero follow.','81':'Watch the free arm of the king and the shoulders of the marching soldiers.','82':'The last two frames are at different times. The commander sees a wider field. Watch the mounted unit transfer out of the group as it falls.'};
 document.getElementById('note').textContent=notes[trial];
 frames.reaction=wide?'0.95 s · Falling':'0.75 s · Impact';
 frames.clash=wide?'1.55 s · Landing':'2.45 s · Aftermath';
 for(let b of document.querySelectorAll('#frames button')) b.textContent=frames[b.value];
 let links=document.querySelectorAll('footer a');
 links[0].href='crosscheck'+trial+'a.md';links[1].href='crosscheck'+trial+'b.md';
''').replace("'crossview79/'","'crossview'+trial+'/'")
s=s.replace('render();\n</script>', '''for(let b of document.querySelectorAll('#trials button')) b.onclick=()=>{state.trials=b.value;render()};
let requested=new URLSearchParams(location.search).get('trial');
if(['79','80','81','82','83'].includes(requested))state.trials=requested;
render();
</script>''')
Path('cross.html').write_text(s)
s=Path('check79.cjs').read_text().replace('["pass78"','["pass79","pass78"').replace('736','752')
s=s.replace("console.log(\"Perspective comparison\"",'''for(let trial of ['79','80','81','82','83']){
 await p.locator('#trials button[value="'+trial+'"]').click();
 console.log("Perspective comparison",trial''').replace('if(seen.size!==9)throw Error("crossview count")','if(seen.size!==9||![...seen].every(x=>x.includes("crossview"+document.querySelector("#trials [aria-pressed=true]").value+"/")))throw Error("crossview count")').replace('}))\n}finally','}))\n}\n}finally')
Path('check82.cjs').write_text(s)
