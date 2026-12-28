from pathlib import Path as P
s=P('prep345.py').read_text().split("s=P('reportField.py')")[0].replace("exec(s.replace(","exec(s.replace(\"{344:'Camera-specific flash'\",\"{346:'Ember trails',344:'Camera-specific flash'\").replace(").replace('[341,345].includes','[341,345,346].includes')
exec(s)
s=P('reportField345.py').read_text().replace('345','346').replace('Diagonal spacing</option>','Diagonal spacing</option><option value="pass345">Downhill stance</option>')
P('reportField346.py').write_text(s)
s=P('verifyField345.py').read_text().replace('end=345','end=346').replace('final345','final346').replace('[341,344])','[341,344,346])').replace('trial in [341,345]','trial in [341,345,346]').replace("'[341,344,345]'","'[341,344,345,346]'").replace('[338,341,344,345]','[338,341,344,345,346]').replace('finish=spacing(345)','finish=spacing(346)')
s=s[:s.index("for f in ['impacts.gd'")]+"""for f in ['formation.gd','champion.gd','camera_motion.gd','troop_contact.gdshader','steed.gd','world.gd']:
 assert Path('final345/'+f).read_bytes()==Path('final346/'+f).read_bytes()
print('Formation, pose and camera code match the reviewed march')
assert spacing(345)==spacing(346)
print('Same clearances confirmed after firelight revision')
"""
P('verifyField346.py').write_text(s)
s=P('testField345.cjs').read_text().replace("'flare',27","'flare',36").replace("'index',32","'index',40").replace('[338,341,344]','[338,341,344,345]')
P('testField346.cjs').write_text(s)
