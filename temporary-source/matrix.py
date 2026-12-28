import sys,json,glob,statistics
def read(tag):
 return [json.loads(l[7:]) for f in glob.glob('.tmp/'+tag+'/*.log') for l in open(f) if l.startswith('RESULT ')]
def appearances(data,role,race):
 count=won=0
 for x in data:
  for t,key in enumerate(['west','east']):
   if int(x[key][role])==race:
    count+=1
    if x['winner']==t: won+=1
 return f'{won}/{count}'
def report(name,ctrl):
 mixed,controls=read(name),read(ctrl)
 for tag,d in [(name,mixed),(ctrl,controls)]:
  if not d: continue
  print(tag,len(d),[sum(x['winner']==t for x in d) for t in range(2)],list(map(sum,zip(*(x['shrines'] for x in d)))),sum(x['winner']==x['first'] for x in d),statistics.median(x['seconds'] for x in d))
 for i in range(4):
  print(i,[appearances(mixed,i,r) for r in range(4 if i in [0,2] else 3)], [appearances([x for x in controls if x['west'][i]!=x['east'][i]],i,r) for r in range(3)] if i in [1,3] else '')
if __name__=='__main__':
 for n in sys.argv[1:]: report('tune'+n,'ctrl'+n)
