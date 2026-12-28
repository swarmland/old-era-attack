from pathlib import Path
import csv
base=Path('.tmp/speed')
with open('art/performance.csv','w') as f:
 w=csv.writer(f,lineterminator='\n')
 w.writerow(['Camera','Preset','Motion','Pair','Build','Mean ms','P95 ms','Median draws','Median primitives'])
 for preset in ['Ultra','Potato']:
  for idx in ['','2','pan']:
   if idx=='pan' and preset=='Potato': continue
   for version in ['original','updated']:
    lines=(base/(version+idx+'-'+preset.lower()+'.log')).read_text().splitlines()
    for n,row in enumerate(lines):
     if 'frame mean' in row:
      v=row.split()
      stats=lines[n+2].split()
      w.writerow([v[0],preset,'Pan' if idx=='pan' else 'Stationary',2 if idx=='2' else 1,version,v[3],v[6],int(float(stats[2])),int(float(stats[4]))])
