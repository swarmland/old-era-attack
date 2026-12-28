import csv,statistics as st
def mm(s):
 m,s=divmod(round(s),60)
 return f'{m}:{s:02}'
for setname in [['base'],['tune','validation'],['final']]:
 g=[r for r in csv.DictReader(open('archipelago-balance.csv')) if r['batch'] in setname]
 if not g:continue
 print(setname,len(g))
 for label,stat in [('matched mean',[int(r['seconds']) for r in g if int(r['pair']) in (2,3)]),('all',[int(r['seconds']) for r in g]),('earliest ready',[min(i for i in [int(r['tide_ready']),int(r['ember_ready'])] if i>=0) for r in g]),('from first unlock',[int(r['seconds'])-min(i for i in [int(r['tide_ready']),int(r['ember_ready'])] if i>=0) for r in g]),('both ready difference',[int(r['ember_ready'])-int(r['tide_ready']) for r in g])]:
  if stat:print(label,'mean median min max',*[mm(x) for x in [st.mean(stat),st.median(stat),min(stat),max(stat)]])
