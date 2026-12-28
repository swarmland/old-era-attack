from pathlib import Path
for version,tag in [(129,'B'),(130,'A')]:
 p=Path('crossview'+str(version))
 assert len(list(p.glob('*.png')))==12
 for view in ('first','hero','army'):
  for key in ('reaction','fall'):
   k=view+key+'.png'
   for review in ('fallpair130','fallcheck130a','fallcheck130b'):
    assert (p/k).read_bytes()==(Path(review)/(tag+k)).read_bytes()
 lines=p.with_suffix('.log').read_text().splitlines()
 assert not any('SCRIPT ERROR' in l or 'SHADER ERROR' in l for l in lines)
 summary=[l for l in lines if l.startswith(('TIME ','MARCH ','FX ','GOAL ','PRINTS '))]
 assert len(summary)==48
 if version==129: old=summary
 else: assert old==summary
print('All 24 frames present. All 12 review inputs identical. Orders, target goals, times, sampled health, effects, footprint counts match.')
