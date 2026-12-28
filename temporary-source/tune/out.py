import json,glob
for f in sorted(glob.glob('.tmp/tune/game*.log')+glob.glob('.tmp/tune/end*.log')):
 for l in open(f):
  if l.startswith('RESULT '):
   d=json.loads(l[7:])
   print(f,d['seconds'],d['winner'],d['method'],list(map(round,d['assault'])),d['shrines'],d['population'])
