from pathlib import Path as P
import re
s=P('wood.html').read_text().replace('value="274"','selected value="274"')
P('wood.html').write_text(s)
s=re.sub('<option .*?</select>','<option value="276">Trial 276</option></select>',s).replace('Woodland comparison','Courtyard and road').replace('>Woods<','>Courtyard<').replace('>Lane<','>Bridge road<').replace('across the crown to compare branch shape, gaps between leaves and shade','to compare mortar depth, weathering and the spacing between stones').replace('left=269','left=274').replace("'grade'","'slabs'").replace('woodAB','slabAB')
P('paving.html').write_text(s)
P('testpaving.cjs').write_text(P('testwood.cjs').read_text().replace('wood.html','paving.html').replace('[272, 273, 274, 275]','[276]').replace('!==30','!==12'))
s=P('verifywood.py').read_text().replace('272,end+1','272,276').replace('for n in range(274,end+1):','''assert events('slabs',274)==events('slabs',276) and len(events('slabs',276))==6
for side,rev in [('A',274),('B',276)]:
 for f in Path(f'slabs{rev}').glob('*.png'):
  for label in 'ab':
   assert f.read_bytes()==Path('slabAB276'+label,side+f.name).read_bytes()
   assert Path('slabAB276'+label+'.md').stat().st_size>300
 print(rev,'six matched paving captures')
for n in [274,275,276]:''')
P('verifytiles.py').write_text(s)
P('scoretiles.py').write_text(P('scorewood.py').read_text().replace('275','276'))
s=P('reportwood.py').read_text().replace("'[Woodland](wood.html)","'[Paving](paving.html) · [Woodland](wood.html)").replace("""'href="wood.html">Woodland""","""'href="paving.html">Paving</a> · <a href="wood.html">Woodland""").replace('Before woodland changes</option>', 'Before woodland changes</option><option value="pass274">New woodland</option><option value="pass275">Alternate tree shapes</option>')
P('reporttiles.py').write_text(s)
