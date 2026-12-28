from pathlib import Path as P
from statistics import mean
import ast,re
for name,job,first,last,labels in [('incline','shadeAB',369,366,['crest','bank']),('incline','shadeAB',363,362,['crest','bank']),('incline','shadeAB',362,366,['crest','march']),('brook','bendAB',366,368,['bend','ford']),('brook','bendAB',367,366,['bend','ford'])]:
 n=max(first,last)
 for side,ver in zip('AB',[first,last]):
  path=P(name+str(ver))
  log=path.with_suffix('.log').read_text()
  assert len(list(path.glob('*.png')))==9 and log.count('SHOT ')==9 and not re.search('SHADER ERROR|SCRIPT ERROR|JS Error',log)
  for view in ['first','hero','army']:
   for phase in labels:
    key=view+phase+'.png'
    for suffix in ['a','b']:
     assert (path/key).read_bytes()==(P(job+str(n)+suffix)/(side+key)).read_bytes()
 print(name,n,'matched all 12 paired images')
for n in [364,365,366,369]:
 lines=P(f'incline{n}.log').read_text().splitlines()
 m=[float(row.split()[3]) for row in lines if row.startswith('SOLE ')]
 assert len(m)==432
 feet=[v for row in lines if row.startswith('SHOE ') for v in ast.literal_eval(row[row.index('['):])]
 assert len(feet)==192
 print(n,'soles',len(m),min(m),max(m),mean(map(abs,m)),'hooves',len(feet),min(feet),max(feet),mean(map(abs,feet)))
for n in [366,367,369]:
 logs=[p.read_text() for p in P('final'+str(n)).glob('*.log') if 'engine' not in p.name]
 print(len(logs),'suites',sum(s.count('PASS ') for s in logs),'passes')
 for s in logs:
  assert 'ERROR:' not in s.replace('ERROR: Condition "ret != noErr"','cert')
for t in ['motion','graphics']:
 assert P(f'final367/{t}.log').read_text().count('PASS ')==P(f'final366/{t}.log').read_text().count('PASS ')
for s in ['formation.gd','champion.gd','world.gd','test_motion.gd','meadow.gdshader','swell.gdshaderinc']:
 assert P('final369',s).read_bytes()==P('../..',s).read_bytes()
 if s!='meadow.gdshader': assert P('final367',s).read_bytes()==P('final368',s).read_bytes()
for side in 'ab':
 for key in ['hero','first','army','battle','site','orders','after','ending']:
  assert P('pass369',key+'.png').read_bytes()==P('p369'+side,key+'.png').read_bytes()
assert not re.search('SHADER ERROR|SCRIPT ERROR|JS Error',P('pass369.log').read_text())
print('broad reviews matched')

assert P('final368/riverstone.gdshader').read_bytes()==P('../../riverstone.gdshader').read_bytes()
assert len(logs)==25 and sum(s.count('PASS ') for s in logs)==3696
for f in ['swell.gdshaderinc','riverstone.gdshader','meadow.gdshader']:
 assert P('final368',f).read_bytes()==P('final369',f).read_bytes()
for name in ('shadeAB363','shadeAB366','shadeAB369','bendAB367','bendAB368','p367','p369'):
 for side in 'ab': assert P(name+side+'.md').stat().st_size>800
