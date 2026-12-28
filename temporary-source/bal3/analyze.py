import csv,statistics as st
games=list(csv.DictReader(open('courtyard-balance.csv')))
for labels in [('baseline',),('rotation',),('holdout',),('rotation','holdout')]:
 group=[r for r in games if r['variant'] in labels]
 if not group:continue
 def lead(r):
  a,b=[int(r[f'{t}_ready']) if int(r[f'{t}_ready'])>=0 else 9999 for t in ('west','east')]
  return 'tie' if a==b else 'west' if a<b else 'east'
 l=[int(r['seconds']) for r in group]
 raids=[int(r['seconds'])-int(r[r['winner']+'_entry']) for r in group if r['method']=='regicide']
 print(labels,len(group),'west win',sum(r['winner']=='west' for r in group),'siege',sum(r['method']=='siege' for r in group),'first/second/same',sum(lead(r)==r['winner'] for r in group),sum(lead(r)!=r['winner'] and lead(r)!='tie' for r in group),sum(lead(r)=='tie' for r in group),'median',st.median(l),'range',min(l),max(l),'entry to end',raids)
