from pathlib import Path
import json,sys,csv
from statistics import median
def games(tag):
 for i in range(12):
  path=Path('.tmp/tuning/study'+str(i)) if tag=='study' else Path('.tmp/tempo/'+tag+str(i))
  if not path.exists(): continue
  for line in path.read_text().splitlines():
   if not line.startswith('RESULT '): continue
   g=json.loads(line[7:])
   kill,t=g['dragons'][0] if g['dragons'] else (-1,-1)
   def left(time):
    return max(0,kill+300-round(time)) if t>=0 and time>=kill else 0
   yield dict(rules=tag,**{k:g[k] for k in 'pair swap west east winner method seconds'.split()},dragon=t,kill=kill,ready=round(g['assault'][t]) if t>=0 else -1,breach=g['gates'][t] if t>=0 else -1,entry=g['entries'][t] if t>=0 else -1,at_ready=left(g['assault'][t]),at_breach=left(g['gates'][t]),at_entry=left(g['entries'][t]),deaths=sum(g['deaths']))
def report(gs):
 if not gs:return
 raids=[g for g in gs if g['dragon']>=0]
 print(gs[0]['rules'],len(gs),'west',sum(g['winner']==0 for g in gs),'siege',sum(g['method']=='siege' for g in gs),'duration',median(g['seconds'] for g in gs),'raids',len(raids),'win',sum(g['dragon']==g['winner'] for g in raids),'deaths',sum(g['deaths'] for g in gs))
 if raids:print('seconds left / coverage',[(k,median(g[k] for g in raids),sum(g[k]>0 for g in raids)) for k in ['at_ready','at_breach','at_entry']])
if __name__=='__main__':
 for tag in sys.argv[1:]:
  gs=list(games(tag))
  report(gs[:12]);report(gs[12:]);report(gs)
