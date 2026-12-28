from pathlib import Path
import re
g=Path("slopes.html").read_text().replace("Horse stance.","Horse stance. The first two trials tested taller grass and larger stones. Trial 190 softened those edges. Trial 191 added broken paving, 192 adjusted the cameras and 193 preserved more of the road.").replace(":'hero';",":'army';")
g=re.sub('<option selected.*?</select>','<option selected value="193">Road on the slope</option><option value="192">Camera clearance</option><option value="191">Scattered paving</option><option value="190">Bevel and turf vs original</option><option value="189">Rejected slab faces</option><option value="188">Taller grass</option></select>',g)
g=re.sub(r'\(\{159:.*?\}\)', '({188:[186,188,188],189:[188,189,188],190:[186,190,186],191:[190,191,191],192:[191,192,191],193:[192,193,193]})',g)
g=g.replace("el('version').onchange=render","if([...el('version').options].some(o=>o.value===params.get('trial')))el('version').value=params.get('trial');\nel('version').onchange=render")
Path('hill194.html').write_text(g)
Path('testhill194.cjs').write_text(Path('testground.cjs').read_text().replace('ground.html','hill194.html').replace('159,160,161,162,166,167','188,189,190,191,192,193'))
s=Path('verify186.py').read_text()
s=s[:s.index('for n,a,b')] + '''for n,a,b in [(188,188,186),(189,188,189),(190,186,190),(191,191,190),(192,191,192),(193,193,192)]:
 for tag,r in [('A',a),('B',b)]:
  assert len(events("grade",r))==6
  for v in ['first','hero','army']:
   for k in ['crest','bank']:
    src=Path("grade"+str(r),v+k+'.png')
    for dest in ['gpair'+str(n),'gcheck'+str(n)+'a','gcheck'+str(n)+'b']:
     assert src.read_bytes()==Path(dest,tag+src.name).read_bytes()
 for label in ['a','b']:assert Path(f'gcheck{n}{label}.md').stat().st_size>300
 print('Terrain',n,'verified A',a,'B',b)
grid=Path("footgrid192.log").read_text()
assert 'OUTLIER' not in grid and grid.count('buried beyond 5 cm 0 / 5184')==3
print('15552 skinned hoof measurements within five centimetres')
''' + s[s.index('logs='):s.index("assert len(events('crossview'")].replace('final186','final194').replace('185,186','186,194')
Path('verify194.py').write_text(s)
