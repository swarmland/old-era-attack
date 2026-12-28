import collections,sys
for file in sys.argv[1:]:
 d=collections.defaultdict(list)
 for l in open(file):
  a=l.split()
  if l.startswith('PAIR'):d[' '.join(a[1:4])].append((int(a[-2])==0,int(a[-1]),a[4],a[5]))
  if l.startswith('FIELD'):d[a[1]].append((int(a[5])==0 and int(a[6])>0,int(a[5]),a[2],a[3]))
 for k,v in d.items():
  print(k,sum(i[0] for i in v),'/',len(v),round(sum(i[1] for i in v)/len(v),1),*[[sum(i[0] for i in v if i[j]==x) for x in sorted(set(i[j] for i in v))] for j in [2,3]])
