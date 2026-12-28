import statistics as st,json,csv,collections as c
from pathlib import Path
d=Path('.tmp/tuning')
def save(path,head,rows):
 with open(path,'w') as f:
  out=csv.writer(f,lineterminator='\n')
  out.writerow(head.split())
  out.writerows(rows)
def duels(name):
 data=[x[5:].strip().split(',') for x in (d/name).read_text().splitlines() if x.startswith('DUEL ')]
 assert len(data)==220
 times=[float(x[-2]) for x in data]
 print(name,st.median(times),min(times),max(times))
 return {tuple(x[:6]):x[6:] for x in data}
a,b=duels('current'),duels('new')
assert a.keys()==b.keys()
save('duel-balance.csv','role_a role_b lineage_a lineage_b late swap before_s before_winner after_s after_winner',[list(k)+a[k]+b[k] for k in a])
teams=[x[6:].split(',') for x in (d/'full').read_text().splitlines() if x.startswith('FIGHT 3v3')]
print('3v3',st.median(float(x[-1]) for x in teams),st.median(float(x[-2]) for x in teams))
def games(name):
 data=[json.loads(x[7:]) for i in range(6) for x in (d/(name+str(i))).read_text().splitlines() if x.startswith('RESULT ')]
 print(name,len(data),st.median(g['seconds'] for g in data),c.Counter(g['winner'] for g in data),c.Counter(g['method'] for g in data),sum(sum(g['deaths']) for g in data))
 assert len(data)==12
 return {(g['pair'],g['swap'],g['west'],g['east']):[g['seconds'],g['winner'],g['method']] for g in data}
a,b=games('base'),games('after')
assert a.keys()==b.keys()
save('progression-matches.csv','pair swap west east before_s before_winner before_method after_s after_winner after_method',[list(k)+a[k]+b[k] for k in a])
