import csv,collections,sys
old=[x[:6]+x[-2:] for x in list(csv.reader(open('lineage-balance.csv')))[1:]]
def results(rows):
 w=collections.Counter()
 for r,b,i,j,l,s,t,v in rows:
  if v=='0': w[r+i]+=1
  if v=='1': w[b+j]+=1
  if r=='0' and b=='1' and l=='1':w['geared'+v]+=1
  w['window']+=30<=float(t)<=90
 print(len(rows),sorted(w.items()))
results(old)
new=[l[5:].strip().split(',') for l in open('.tmp/qa15/'+sys.argv[1]) if l.startswith('DUEL')]
results(new)
for a,b in zip(old,new):
 if a[-1]!=b[-1]:print(*a,'->',*b[-2:])
