from pathlib import Path
s=Path('site.html').read_text().replace("site109/'+view","site110/'+view").replace("homes108/A'+view","site109/'+view").replace('sitecheck109','sitecheck110').replace('Building foundations','Roof framing')
s=s[:s.index('<p>Drag')]+'''<p>Both frames show the same stage of construction. On the right, look along the ridge above the rafters, between the outer trusses and at the base of the scaffold posts.</p>\n'''+s[s.index('<div class="controls"'):]
Path('frame.html').write_text(s)
s=Path('before110.html').read_text().replace('<nav></nav><p>', '<nav></nav><p><a href="frame.html">Roof framing →</a> · ')
Path('index.html').write_text(s)
s=Path('check109.cjs').read_text()
a=s.index("await p.goto('file://'+__dirname+'/site.html')")
b=s.index("await p.goto('file://'+__dirname+'/ranks.html')")
s=s[:b]+s[a:b].replace('site.html','frame.html').replace("'Site'","'Roof'")+s[b:]
Path('check110.cjs').write_text(s)
s=Path('verify109.py').read_text().replace("('sitepair109','sitecheck109',6)","('sitepair110','sitecheck110',6),('sitepair109','sitecheck109',6)").replace("'pass109','site109'","'pass109','site109','site110'").replace("Path('final109')","Path('final110')")
s+="""
for key in ['first','hero','army']:
 for tag,src in [('A','site109/'),('B','site110/')]:
  assert Path('sitepair110/'+tag+key+'.png').read_bytes()==Path(src+key+'.png').read_bytes()
print('Roof comparison matched both sets of review images')
"""
Path('verify110.py').write_text(s)
