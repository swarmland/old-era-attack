import statistics as st,collections as c,json,sys
from pathlib import Path
d=Path('.tmp/tuning')
def games(key):
 return [json.loads(x[7:]) for i in range(12) if (p:=d/(key+str(i))).exists() for x in p.read_text().splitlines() if x.startswith('RESULT ')]
def report(key):
 gs=games(key)
 if not gs:return
 first=lambda g: min(range(2),key=lambda i:g['assault'][i] or 5000)
 print(key,len(gs),'median',st.median(g['seconds'] for g in gs),'east',sum(g['winner']==1 for g in gs),'routes',c.Counter(g['method'] for g in gs),'assault wins',sum(first(g)==g['winner'] for g in gs),'first kill wins',sum(g['first']==g['winner'] for g in gs),'dragon wins',sum(g['dragons'] and g['dragons'][0][1]==g['winner'] or 0 for g in gs))
 print('unlock gap',st.median(abs((g['assault'][0] or g['seconds'])-(g['assault'][1] or g['seconds'])) for g in gs),'both unlocked',sum(min(g['assault'])>0 for g in gs),'hero deaths',[sum(sum(g['deaths'][i::4]) for g in gs) for i in range(3)])
 for g in gs:
  print(g['pair'],g['swap'],g['west'],g['east'],g['winner'],g['method'],g['seconds'],[round(x) for x in g['assault']],g['shrines'],g['dragons'],g['deaths'])
if __name__=='__main__':
 for k in sys.argv[1:]:report(k)
