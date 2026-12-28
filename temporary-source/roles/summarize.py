from collections import Counter
from statistics import median
rows=[l[5:].strip().split(',') for l in open('.tmp/roles/matrix') if l.startswith('DUEL ')]
print(len(rows),median(float(r[6]) for r in rows),sum(30<=float(r[6])<=90 for r in rows))
print(Counter((r[0]+r[1],r[4],r[-1]) for r in rows if r[0]!=r[1]))
print([r for r in rows if not 30<=float(r[6])<=90])
