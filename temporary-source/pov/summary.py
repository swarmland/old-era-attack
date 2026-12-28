import json, math,collections as co
from pathlib import Path
def trace():
 rows=[]
 for line in open('trace.jsonl'):
  try: rows.append(json.loads(line))
  except: break
 return rows
def mm(t):return '%02d:%02d'%divmod(t,60)
if __name__=='__main__':
 rows=trace()
 for i in (0,1,2,4,5,6):
  data=[x['heroes'][i] for x in rows]
  stuck=[]
  start=0
  last=0
  for j,b in enumerate(data):
   if b[2]<=0 or math.dist(data[start][:2],b[:2])>1 or j==len(data)-1:
    if j-start>35:
     stuck.append((j-start,mm(start),[round(z,1) for z in data[start][:2]],rows[j]['attacks'][i]-rows[start]['attacks'][i],sorted(set(x[3] for x in data[start:j]))))
    start=j+1 if b[2]<=0 else j
  print(i,'long holds',sorted(stuck,reverse=True)[:4],'attacks',rows[-1]['attacks'][i],'deaths',data[-1][4],'ammo',set(str(x[8]) for x in data) if i%4==1 else '-')
 for i in range(2):
  print('team',i)
  prev=None
  for j,row in enumerate(rows):
   c=row['cities'][i]
   info=[c[2],c[3],c[6]<3600,c[7]<950,c[7]<=0,row['dragon'],row['winner']]
   if prev!=info:
    print(mm(j),info,'population',c[1],'loss',c[9],'stock',c[0])
    prev=info
 print(len(rows),rows[-1]['cities'])
