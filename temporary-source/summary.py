import sys,glob,statistics as s,json,collections as c
for name in sys.argv[1:]:
 d=[json.loads(l[7:]) for f in glob.glob('.tmp/'+name+'/*.log') for l in open(f) if l.startswith('RESULT ')]
 if not d: continue
 d.sort(key=lambda x:(x['pair'],x['swap']))
 print(name,len(d),'wins',c.Counter(x['winner'] for x in d),'seconds min med max',min(x['seconds'] for x in d),s.median(x['seconds'] for x in d),max(x['seconds'] for x in d),'first kill wins',sum(x['first']==x['winner'] for x in d),'sweeps',sum(x['winner']!=y['winner'] for x,y in zip(d[::2],d[1::2])))
 print('levels', [round(s.mean(v),1) for v in zip(*(x['levels'] for x in d))],max(max(x['levels']) for x in d),'deaths',[round(s.mean(v),1) for v in zip(*(x['deaths'] for x in d))],'shrines',list(map(sum,zip(*(x['shrines'] for x in d)))))
 for i in range(4):
  print(i,[(sum(x['winner']==t for x in d for t,side in enumerate(['west','east']) if int(x[side][i])==r),sum(int(x[side][i])==r for x in d for side in ['west','east'])) for r in range([4,3,4,3][i])])
 print('pairs',[(x['west'],x['east'],x['winner'],y['winner']) for x,y in zip(d[::2],d[1::2])])
