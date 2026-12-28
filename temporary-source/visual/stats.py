import csv,sys,statistics as st
for label in sys.argv[1:]:
 with open('.tmp/visual/'+label+'/frames.csv') as f: data=list(csv.DictReader(f))
 print(label,'windows',len(data))
 for i in range(4):
  rows=[r for r in data[4:] if int(r['role'])==i and int(r['frames'])%600==0]
  if not rows:continue
  print(i,*['%s %.1f/%.1f'%(k,st.median(float(r[k]) for r in rows),max(float(r[k]) for r in rows)) for k in ['mean_ms','p95_ms','max_ms','static_MB']])
 print('worst p95 frames',[(r['frames'],r['p95_ms']) for r in sorted(data,key=lambda r:-float(r['p95_ms']))[:4]])
