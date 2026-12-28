import json
for k,(v,f) in json.load(open('kit.json')).items():
 if k not in ('wizard','warrior'):continue
 print(k)
 groups=[]
 for c,*ids,part in f:
  if part: continue
  s=set(ids)
  while groups and s.intersection(groups[-1][1]):s|=groups.pop()[1]
  groups.append((c,s))
 for c,s in groups:
  if len(s)<6:continue
  dims=list(zip(*(v[i] for i in s)))
  print(c,*['%.2f'%(sum(x)/len(x)) for x in dims],'/',' '.join('%.2f'%(max(x)-min(x)) for x in dims))
