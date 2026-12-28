from check import games,median,csv,Path
groups={t:list(games(t)) for t in ('study','early','wake')}
prior=list(csv.DictReader(open('assault-balance.csv')))
for old,g in zip([x for x in prior if x['rules']=='final'],groups['study'],strict=True):
 for k in ['pair','swap','west','east','winner','method','seconds']:
  assert old[k]==str(g[k])
 assert old['first_dragon']==str(g['dragon'])
for k,n in [('early',24),('study',24),('wake',12)]:
 assert len(groups[k])==n and all(g['winner']>=0 for g in groups[k])
 for a,b in zip(groups['study'][:n],groups[k],strict=True):
  assert all(a[s]==b[s] for s in ('west','east','pair','swap'))
  assert b['at_breach']!=0 or b['kill']<0 or b['breach']!=b['kill']+300
with open('raid-balance.csv','w') as f:
 writer=csv.DictWriter(f,fieldnames=list(groups['study'][0]),lineterminator='\n')
 writer.writeheader()
 for k,t in [('study','20:00'),('wake','22:00'),('early','21:30')]:
  for g in groups[k]:
   writer.writerow(dict(g,rules=t))
for name,start,end in [('Tuning',0,12),('Validation',12,24),('All',0,24)]:
 for k,t in [('study','20:00'),('wake','22:00'),('early','21:30')]:
  gs=groups[k][start:end]
  if not gs or len(gs)!=end-start: continue
  d=[g for g in gs if g['dragon']>=0]
  n=len(gs)
  s=sum(g['method']=='siege' for g in gs)
  w=sum(g['winner']==0 for g in gs)
  dur=median(g['seconds'] for g in gs)
  print(f"| {name} | {t} | {sum(g['at_breach']>0 for g in d)}/{len(d)} | {sum(g['at_entry']>0 for g in d)}/{len(d)} | {sum(g['winner']==g['dragon'] for g in d)}/{len(d)} | {s}/{n-s} | {w}/{n-w} | {int(dur//60)}:{dur%60:04.1f} |")
