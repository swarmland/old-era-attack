from matrix import *
for n in sys.argv[1:]:
 for i in [0,2]:
  for k in '012':
   d=[x for x in read('heroes'+n) if x['west'][i]!=x['east'][i] and x['west'][1]==k]
   print(n,i,k,[appearances(d,i,r) for r in range(4)])
