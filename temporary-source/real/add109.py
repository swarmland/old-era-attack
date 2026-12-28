from pathlib import Path
s=Path('homes.html').read_text().replace('homes108/B','homes108/A').replace("homes108/A'+view+'.png';\n slide", "site109/'+view+'.png';\n slide").replace('Before · B','Before · A').replace('After · A','After · B').replace('homecheck108','sitecheck109').replace('the old soil on the left with the revised surface on the right','the first revision on the left with wider grass clearance and supported timber on the right')
Path('site.html').write_text(s)
s=Path('index.html').read_text().replace('<nav></nav><p>','<nav></nav><p><a href="site.html">Timber and grass clearance →</a> · ').replace('Overhead impact →','Rejected flash test →').replace('selected value="pass100"', 'value="pass100"').replace('<select id="baseline">','<select id="baseline"><option selected value="pass105">Before building changes</option>').replace("src='pass105/'","src='pass109/'")
Path('index.html').write_text(s)
s=Path('check108.cjs').read_text().replace('["pass100"', '["pass105","pass100"').replace('n!==848','n!==864')
a=s.index("await p.goto('file://'+__dirname+'/homes.html')")
b=s.index("await p.goto('file://'+__dirname+'/ranks.html')")
s=s[:b]+s[a:b].replace('homes.html','site.html').replace("'Homes'","'Site'")+s[b:]
Path('check109.cjs').write_text(s)
s=Path('verify108.py').read_text().replace("('homes108','homecheck108',6)","('sitepair109','sitecheck109',6),('pass109','p109',8),('homes108','homecheck108',6)").replace("('homes108','crossview107','pass105')","('homes108','crossview107','pass105','pass109','site109')")
s+="""
for key in ['first','hero','army']:
 for tag,src in [('A','homes108/A'),('B','site109/')]:
  assert Path('sitepair109/'+tag+key+'.png').read_bytes()==Path(src+key+'.png').read_bytes()
s=Path('readback109.log').read_text()
assert s.count('CPU 0.0 texture 0.0')==3 and 'RESTORE 0.00392' in s
logs=[p for p in Path('final109').glob('*.log') if '-engine' not in p.name]
assert len(logs)==15
total=0
for p in logs:
 for line in p.read_text().splitlines():
  assert 'ERROR:' not in line or 'noErr' in line,(p,line)
  total+=line.startswith('PASS ')
print(total,'tests across',len(logs),'suites')
"""
Path('verify109.py').write_text(s)
