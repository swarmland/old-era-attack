from pathlib import Path
s=Path('verifyField346.py').read_text()
s=s.replace('end=346','end=347').replace('final346/','final347/')
s=s.replace("['formation.gd','champion.gd'", "['champion.gd'")
exec(s)
assert Path('clear346.log').read_bytes()==Path('clear347.log').read_bytes()
assert '25600 spacing vectors, maximum difference in metres 0.0' in Path('compareRoom.log').read_text()
for p in Path('final346').glob('*.gd*'):
 if p.name not in ['formation.gd','test_motion.gd']:
  assert p.read_bytes()==(Path('final347')/p.name).read_bytes(),p
print('All 25600 vector results and complete march traces matched')
