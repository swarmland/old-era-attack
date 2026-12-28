from compare import games,st,c
from pathlib import Path
import sys,csv
def rows(key,lo,hi):
 return {(g['pair'],g['swap']):g for g in games(key) if lo<=g['pair']<hi}
def metric(gs):
 if not gs:return
 n=len(gs)
 d=[g['seconds'] for g in gs]
 gate=[g['seconds']-min(x for x in g['gates'] if x>0) for g in gs if max(g['gates'])>0]
 entries=[g['seconds']-min(x for x in g['entries'] if x>0) for g in gs if max(g['entries'])>0]
 print('n',n,'seconds',st.median(d),min(d),max(d),'W',sum(g['winner']==0 for g in gs),'siege',sum(g['method']=='siege' for g in gs),'first gate',len(gate),st.median(gate) if gate else '-','entry',len(entries),st.median(entries) if entries else '-','dragon',sum(bool(g['dragons']) and g['dragons'][0][1]==g['winner'] for g in gs),'timeout',sum(g['winner']<0 for g in gs))
def save(keys):
 with open('assault-balance.csv','w') as f:
  writer=csv.writer(f,lineterminator='\n')
  writer.writerow('rules pair swap west east winner method seconds west_ready east_ready west_breach east_breach west_entry east_entry first_dragon'.split())
  for key,label in zip(keys,['baseline','gate_and_wave','final']):
   for g in games(key):
    writer.writerow([label]+[g[x] for x in 'pair swap west east winner method seconds'.split()]+[round(x) for x in g['assault']]+g['gates']+g['entries']+[g['dragons'][0][1] if g['dragons'] else -1])
if __name__=='__main__':
 for key in ['navbase','window','study']:
  print(key)
  for lo,hi in [(0,6),(6,12),(0,12)]:
   metric(list(rows(key,lo,hi).values()))
 if 'save' in sys.argv:
  assert rows('navbase',0,12).keys()==rows('study',0,12).keys()
  save(['navbase','window','study'])
