import statistics as st,json,glob,csv
from pathlib import Path
with open('fight-matches.csv','w') as f:
 w=csv.writer(f,lineterminator='\n')
 w.writerow(['towers','courtyard','king_hp','king_attack','pair','swap','west','east','seconds','winner','method','west_keep_hp','east_keep_hp'])
 for name,stats in [('final',[6,6,1800,22]),('middlePair',[8,8,3000,65]),('keepPair',[10,10,3600,85]),('courtPair',[6,10,3600,85]),('holdout',[10,10,3600,85])]:
  games=[json.loads(s[7:]) for file in sorted(glob.glob('.tmp/fights/'+name+'?')) for s in open(file) if s.startswith('RESULT ')]
  if not games: continue
  print(name,len(games),st.median(g['seconds'] for g in games),sum(g['winner'] for g in games),sum(g['method']=='regicide' for g in games),[g['seconds'] for g in games],[g['winner'] for g in games])
  for g in games:
   w.writerow(stats+[g[k] for k in ['pair','swap','west','east','seconds']]+[['west','east','timeout'][g['winner']],g['method']]+g['keep_hp'])
