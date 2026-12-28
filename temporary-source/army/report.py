import re,sys,collections
rows=collections.defaultdict(list)
for l in open('.tmp/army/'+sys.argv[1]):
 m=re.match(r'(heavy|levy) (\d) (\d) (\d/\d) \[(\d+), (\d+), (.*?),',l)
 if not m:continue
 k,r,d,h,n,hp,t=m.groups()
 rows[k,r,d].append((h,int(n),int(hp),float(t)))
for (k,r,d),v in rows.items():
 print(k,r,d,sum(hp==0 for h,n,hp,t in v),' '.join(h+':'+str(hp if hp else n) for h,n,hp,t in v if (hp==0)!=(k=='heavy')))
