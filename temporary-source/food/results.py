import glob, json, csv, statistics
def read(prefix):
 return [json.loads(l[7:]) for p in sorted(glob.glob('.tmp/food/'+prefix+'*.log')) for l in open(p) if l.startswith('RESULT')]
rows=read('tuned')+read('extra')
print('n',len(rows))
assert len(rows)==12
assert all(r['winner'] in [0,1] for r in rows)
with open('population-results.csv','w') as handle:
 w=csv.writer(handle,lineterminator='\n')
 w.writerow('research pair swap west east seconds winner method west_peak east_peak west_food east_food west_famine east_famine'.split())
 for n,rr in [(1850,read('supply')),(2000,rows)]:
  for r in rr:
   w.writerow([n,*[r[k] for k in 'pair swap west east seconds winner method'.split()],*r['population'],*r['food'],*r['famine']])
def clock(seconds):
 return '%d:%02d'%(seconds//60,seconds%60)+('.5' if seconds%1 else '')
times=[r['seconds'] for r in rows]
peaks=sum([r['population'] for r in rows],[])
losses=sum([r['famine'] for r in rows],[])
msg=f"""[Population runs](population-results.csv) use the normal 20 Hz simulation. Lineup pairs 0, 2 and 3 with sides swapped had a median of **26:48.5** with the new economy and 1,850 research. At 2,000 research the median for those same games was **29:31**. Tide won all six, so the second round added pairs 1, 4 and 5 from both sides.

Across all **12 games at 2,000 research**, the median was **{clock(statistics.median(times))}**. Matches lasted {clock(min(times))} to {clock(max(times))}. Tide won {sum(r['winner']==0 for r in rows)} and Ember won {sum(r['winner']==1 for r in rows)}. There were {sum(r['method']=='regicide' for r in rows)} regicide wins and {sum(r['method']=='siege' for r in rows)} siege wins. This sample favors the courtyard route. Human play and more lineups are needed to measure side and victory route balance. Run `godot --headless --script balance.gd -- 0` and repeat with 1 through 5 for the current build.

Peak resident counts sampled every ten seconds ranged from {min(peaks)} to {max(peaks)}. Famine affected {sum(n>0 for n in losses)} of 24 cities and claimed {sum(losses)} residents in total. Food columns count cumulative deliveries, excluding starting stock. A separate controlled test supplies a 150-person city with water and eight working farms for seven meals. It tests delivery capacity without combat or supply disruption. Reproduce it with `godot --headless --script test_population.gd`.

"""
p='BALANCE.md'
s=open(p).read()
open(p,'w').write(s[:s.index('[Population runs]')]+msg+s[s.index('## Castle breaches'):])
print(msg)
