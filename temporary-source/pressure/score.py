import statistics as st,json,glob,csv
def read(prefix):
 return sorted([json.loads(l[7:]) for p in glob.glob('.tmp/'+prefix+'*.log') for l in open(p) if l.startswith('RESULT')],key=lambda r:(r['pair'],r['swap']))
base=read('food/tuned')+read('food/extra')
trial=read('pressure/trial')
new=read('pressure/new')
def summary(rows):
 if not rows:return
 ts=[x['seconds'] for x in rows]
 print(len(rows), 'median',st.median(ts),'range',min(ts),max(ts),'Tide',sum(x['winner']==0 for x in rows),'siege',sum(x['method']=='siege' for x in rows),'timeouts',sum(x['winner']==-1 for x in rows),'dragon winner',sum(bool(x['dragons']) and x['winner']==x['dragons'][0][1] for x in rows),'both ready',sum(min(x['assault'])>=0 for x in rows))
for rows in [base,trial,new,trial+new]:summary(rows)
for x in trial+new:print(*[x[k] for k in ['pair','swap','winner','seconds','method','keep_hp','entries','gates']])
if len(trial)==len(new)==len(base)==12:
 with open('castle-balance.csv','w') as f:
  w=csv.writer(f,lineterminator='\n')
  keys='pair swap west east seconds winner method'.split()
  w.writerow(['build']+keys+' west_ready east_ready west_breach east_breach west_entry east_entry west_keep_hp east_keep_hp'.split())
  for label,rows in [('previous',base),('revised',trial+new)]:
   for x in rows:w.writerow([label]+[x[k] for k in keys]+[round(r) for r in x['assault']]+x['gates']+x['entries']+x.get('keep_hp',['','']))
