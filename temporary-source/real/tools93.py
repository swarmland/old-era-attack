from pathlib import Path
s=Path('verify83.py').read_text().replace("('pass83','p83',8)","('pass83','p83',8),('pass93','p93',8)"+''.join(",('grades%d','gradecheck%d',6)"%(n,n) for n in [84,85,87,92,93]))
s+="""
for n,a,b in [(84,84,83),(85,84,85),(87,83,87),(92,92,83),(93,83,93)]:
 for prefix,number in [('A',a),('B',b)]:
  for key in ['first','hero','army']:
   assert Path(f'grade{number}/{key}.png').read_bytes()==Path(f'grades{n}/{prefix}{key}.png').read_bytes()
 print("Blind pair verified",n)
"""
Path('verify93.py').write_text(s)
s=Path('gallery83.py').read_text()
s=s[:s.index('s=Path')]+'''s=Path('through83.html').read_text().replace("'pass83/'","'pass93/'").replace('<option selected value="pass79">','<option selected value="pass83">Before the summit revisions</option><option value="pass79">').replace('p83a.md','p93a.md').replace('p83b.md','p93b.md')
s=s.replace('<nav></nav><p>','<nav></nav><p><a href="summit.html">Compare the summit in all three views →</a> · ')
s=s[:s.index('Rounds 80–83 change')]+"""Round 93 updates the rock surface, foot contact and posture on the raised terrain. Select Battle or compare the three views in the summit gallery. """+s[s.index('The goal is 8/10'):]
'''+s[s.index('rows='):]
Path('gallery93.py').write_text(s)
s=Path('check83.cjs').read_text().replace('["pass82"','["pass83","pass82"').replace('768','784')
s=s.replace('}finally{await b.close()',"""await p.goto('file://'+__dirname+'/summit.html')
console.log('Summit',await p.evaluate(async()=>{
 let seen=new Set(), choice=document.querySelector('select')
 for (let option of choice.options){
  choice.value=option.value;choice.dispatchEvent(new Event('change'))
  for(let button of document.querySelectorAll('button')){
   button.click()
   for(let img of document.images){
    await img.decode()
    if(img.naturalWidth!==1152||img.naturalHeight!==720||!img.src.endsWith('/'+button.value+'.png'))throw Error('summit capture')
    seen.add(img.src)
   }
   if(!document.getElementById('after').src.includes('grade'+option.value+'/'))throw Error('wrong iteration')
  }
 }
 let range=document.querySelector('input');range.value=33;range.dispatchEvent(new Event('input'))
 if(seen.size!==18||document.getElementById('rule').style.left!=='33%')throw Error('summit slider')
 return seen.size
}))
}finally{await b.close()""")
Path('check93.cjs').write_text(s)
