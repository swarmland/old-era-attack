from pathlib import Path
import re
exec(Path('verify186.py').read_text().replace('final186','final187').replace('185,186','186,187'))
assert len(events('crossview',187))==12
def timeline(n):
 return [l for l in Path(f'crossview{n}.log').read_text().splitlines() if l.startswith(('MARCH ','GOAL ','TIME ','FX ','PRINTS '))]
assert timeline(186)==timeline(187)
print('Same accepted orders, goals, HP, printed contacts and effect counts in both runs')
for tag,n in [('A',187),('B',186)]:
 for view in ['first','hero','army']:
  for time in ['reaction','fall']:
   name=view+time+'.png'
   for dest in ['plumepair187','plumecheck187a','plumecheck187b']:
    assert Path('crossview'+str(n),name).read_bytes()==Path(dest,tag+name).read_bytes()
for who in 'ab':assert Path('plumecheck187'+who+'.md').stat().st_size>300
print('12 effect comparison frames matched both reviews')
