import csv,json,statistics as st
from pathlib import Path
paths={
'baseline':['.tmp/meta2/after.log','.tmp/bal3/both_1.log','.tmp/meta2/new.log','.tmp/bal3/both_3.log'],
'escort':['.tmp/bal3/escort_%d.log'%i for i in [0,2]],
'intercept':['.tmp/bal3/intercept_%d.log'%i for i in [0,2]],
'refresh':['.tmp/bal3/both_0%d.log'%i for i in range(4)],
'courtyard':['.tmp/bal3/both_00%d.log'%i for i in range(4)],
'formation':['.tmp/bal3/both_000%d.log'%i for i in range(4)],
'rotation':['.tmp/bal3/mirror_%d.log'%i for i in range(4)],
'holdout':['.tmp/bal3/both_%d.log'%i for i in (4,5)]
}
with open('courtyard-balance.csv','w') as f:
 w=csv.writer(f,lineterminator='\n')
 w.writerow('variant pair swap west east winner method seconds west_ready east_ready west_breach east_breach west_entry east_entry west_keep_hp east_keep_hp'.split())
 for stage,files in paths.items():
  games=[]
  for file in files:
   for line in Path(file).read_text().splitlines():
    if not line.startswith('RESULT '):continue
    d=json.loads(line[7:]);games.append(d)
    w.writerow([stage,d['pair'],d['swap'],d['west'],d['east'],['west','east','timeout'][d['winner']],d['method'],d['seconds'],*map(round,d['assault']),*d['gates'],*d['entries'],*d['keep_hp']])
  if games:
   def early(d):
    x,y=[v if v>=0 else 1e9 for v in d['assault']]
    return -2 if x==y else int(x>y)
   secs=[d['seconds'] for d in games]
   print(stage,len(games),'west',sum(d['winner']==0 for d in games),'siege',sum(d['method']=='siege' for d in games),'first won', sum(d['winner']==early(d) for d in games),'before response',sum(-1 in d['assault'] for d in games),'seconds',min(secs),st.median(secs),max(secs))
