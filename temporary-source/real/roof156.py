from pathlib import Path
s=Path('yard.html').read_text().replace('Building a hall','Closing the roof')
s=s[:s.index('<p>Drag')]+'''<p>Earlier on the left, updated on the right. Compare the roof at 63% and 73%. The original lost the timber frame when the third platform went up. Drag to compare the support beams behind the roof tiles.</p>
'''+s[s.index('<div class="controls">'):]
s=s[:s.index('<select')]+'''<a href="yard.html">Compare the first lift</a>
<nav id="times"><button value="frame">55% · Trusses</button><button value="eaves">63% · Eaves</button><button value="tile">73% · Tiles</button><button value="ridge">86% · Ridge</button><button value="clear">96% · Scaffold down</button><button value="done">100% · Finish</button></nav>
'''+s[s.index('</div>\n<div class="readout"'):]
s=s.replace("phase='early'","phase='eaves'").replace("el('version').onchange=render","")
s=s[:s.index(" const n=el")]+''' const left=154,right=156,n=156;
 el('note').textContent='The paired reviews cover 63% and 73% completion. A is the earlier frame. B keeps the trusses until the tiles meet at the ridge. The other four stages show the transition.';
'''+s[s.index(' times.forEach(btn=>btn.setAttribute'):]
s=s.replace("'yardreview'","'stagereview'").replace("'yard'+","'stages'+")
Path('roof156.html').write_text(s)
p=Path('yard.html')
p.write_text(p.read_text().replace('<a href="index.html">All scenes</a>','<a href="roof156.html">Follow the roof to completion</a><a href="index.html">All scenes</a>'))
p=Path('testyard.cjs')
p.write_text(p.read_text().replace(' for(let w of',''' await p.goto('file://'+__dirname+'/roof156.html')
 console.log(await p.evaluate(async()=>{
 let set=new Set()
 for(let v of document.querySelectorAll('#views button')){
  v.click()
  for(let t of document.querySelectorAll('#times button')){
   t.click()
   for(let im of document.images){await im.decode();set.add(im.src)}
  }
 }
 if(set.size!==36)throw Error('Stages '+set.size)
 return [set.size,'roof images']
 }))
 for(let w of'''))
