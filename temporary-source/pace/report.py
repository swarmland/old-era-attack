import pathlib,json,sys,csv,statistics as st,re
root=pathlib.Path('.tmp/pace')
def fmt(t):
 t=round(t)
 return f'{t//60}:{t%60:02d}'
rows=[]
for path in sorted(root.glob('*/log')):
 name=path.parent.name
 phase=re.sub(r'\d+$','',name)
 if phase not in ['base','tune','validation','final']:continue
 lines=path.read_text().splitlines()
 if any('ERROR:' in l and 'noErr' not in l for l in lines):print('errors',name);continue
 result=[json.loads(l[7:]) for l in lines if l.startswith('RESULT ')]
 if not result:
  if 'progress' in sys.argv:print(name,next((l[:65] for l in reversed(lines) if l.startswith('AT ')),'running'))
  continue
 r=result[0]
 def first(field):return min([v for v in r[field] if v>=0],default=-1)
 time=r['ticks']/20 if 'ticks' in r else r['seconds']
 row=dict(batch=phase,pair=r['pair'],swap=r['swap'],tide=r['west'],ember=r['east'],research=r.get('research',2100 if phase=='base' else 3060),wake=r['wake'],seconds=round(time),winner=r['winner'],method=r['method'],tide_ready=round(r['assault'][0]),ember_ready=round(r['assault'][1]),breach=first('gates'),entry=first('entries'),palace_hit=first('keep_hits'),first_dragon=r['dragons'][0][0] if r['dragons'] else -1)
 rows.append(row)
 if 'list' in sys.argv:print(name,fmt(time),r['method'],r['winner'],r['assault'],first('gates'),first('keep_hits'),r['dragons'][:1])
for batch in ['base','tune','validation','final','all_new']:
 games=[r for r in rows if (r['batch'] in ['tune','validation'] if batch=='all_new' else batch==r['batch'])]
 if not games:continue
 t=[r['seconds'] for r in games if r['winner']>=0]
 print(batch,len(t),'of',len(games),'mean/median/min/max',*[fmt(x) for x in [st.mean(t),st.median(t),min(t),max(t)]] if t else [],'Tide wins',sum(r['winner']==0 for r in games),'Siege',sum(r['method']=='siege' for r in games),'Dragon',sum(r['first_dragon']>=0 for r in games))
if 'save' in sys.argv:
 with open('archipelago-balance.csv','w') as file:
  writer=csv.DictWriter(file,fieldnames=rows[0].keys(),lineterminator='\n')
  writer.writeheader();writer.writerows(rows)
