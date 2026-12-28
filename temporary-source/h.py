from matrix import *
for n in sys.argv[1:]:
 d=read('heroes'+n)
 for i in [0,2]:
  rows=[x for x in d if x['west'][i]!=x['east'][i]]
  print(n,i,len(rows),[appearances(rows,i,r) for r in range(4)])
