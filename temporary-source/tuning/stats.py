import sys,statistics as st,json,glob,collections as c
for f in sys.argv[1:]:
 data=[x[5:].strip().split(',') for x in open('.tmp/tuning/'+f) if x.startswith('DUEL ')] if not f.endswith('base') else []
 if data:
  print(f,len(data))
  wins=c.Counter()
  for k in sorted(set((r,o,l) for r,o,i,j,l,s,t,w in data)):
   d=[row for row in data if (row[0],row[1],row[4])==k]
   T=[float(x[-2]) for x in d]
   print(''.join(k),'%.1f'%st.median(T),sum(v<30 for v in T),sum(v>90 for v in T),dict(c.Counter(x[-1] for x in d)))
  for r,o,i,j,l,s,t,w in data:
   if r==o and w!='-1':wins[(r,[i,j][int(w)])]+=1
  print(sorted(wins.items()))
 else:
  games=[json.loads(s[7:]) for log in sorted(glob.glob('.tmp/tuning/'+f+'?')) for s in open(log) if s.startswith('RESULT ')]
  if not games:continue
  print(f,len(games),st.median(g['seconds'] for g in games),sum(g['winner'] for g in games),sum(g['method']=='regicide' for g in games),[g['winner'] for g in games])
  for i in range(4):
   print(i,dict(c.Counter(g[['west','east'][g['winner']]][i] for g in games if g['winner']>=0)))
