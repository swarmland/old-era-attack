import json,glob
for p in sorted(glob.glob('.tmp/tuning/*.log')):
 for line in open(p):
  if line.startswith("RESULT"):
   r=json.loads(line[7:])
   print(p.split('/')[-1],r['swap'],r['seconds'],r['method'],r['winner'],r['gates'],r['entries'],r['guards'],r['dragons'],sum(r['deaths']))
