import sys,collections
for file in sys.argv[1:]:
 d=collections.defaultdict(list)
 for line in open(file):
  if not line.startswith("DUEL "):continue
  a,b,i,j,t,s,v,w=line.split()[1].split(',')
  d[a+b+t].append((i,j,float(v),int(w)))
 print(file)
 for k,l in d.items():
  print(k,len(l),sum(x[3]==0 for x in l),sum(30<=x[2]<=90 for x in l),round(sum(x[2] for x in l)/len(l)),''.join('D' if w<0 else str(w) for i,j,v,w in l[::2]))
