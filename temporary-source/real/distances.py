from pathlib import Path
import sys,statistics
for n in sys.argv[1:]:
 rows=[s.split() for s in Path(f'clear{n}.log').read_text().splitlines() if s.strip()]
 points=[(int(j),int(i),int(k),float(d)) for tag,*row in rows if tag=='AXIS' for j,i,k,d in [row]]
 if len(points)!=1656:print(n,'incomplete',len(points));continue
 for rider in [True,False]:
  count=[d for j,i,k,d in points if (k<8)==rider]
  last=[d for j,i,k,d in points if (k<8)==rider and j==17]
  print(n,'horses' if rider else 'infantry','min',round(min(count),3),'below .65/.8/1.0',*[sum(x<w for x in count) for w in [.65,.8,1]],'end',*[round(v,3) for v in sorted(last)[:6]])
 print('Hero min',min(float(row[4]) for row in rows if row and row[0]=='SPACE'))
