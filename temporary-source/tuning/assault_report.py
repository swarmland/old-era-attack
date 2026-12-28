from studyreport import rows,save,st
from pathlib import Path
def format_time(t):
 return '%d:%02d'%(t//60,t%60)+('.5' if t%1 else '')
def summary(key,lo,hi):
 gs=list(rows(key,lo,hi).values())
 assert len(gs)==(hi-lo)*2 and all(g['winner'] in [0,1] for g in gs)
 n=len(gs)
 west=sum(g['winner']==0 for g in gs)
 siege=sum(g['method']=='siege' for g in gs)
 after=st.median(g['seconds']-min(t for t in g['gates'] if t>=0) for g in gs)
 return f"{siege} / {n-siege} | {west} / {n-west} | {format_time(st.median(g['seconds'] for g in gs))} | {after:g} s"
def remaining(key):
 gs=list(rows(key,0,12).values())
 left=[g['dragons'][0][0]+300-round(g['assault'][g['dragons'][0][1]]) for g in gs if g['dragons']]
 return f"{st.median(left):g} s ({len(left)} games)"
def write():
 table=[]
 for lo,hi,label in [(0,6,'Tuning'),(6,12,'Validation'),(0,12,'All')]:
  for key,title in [('navbase','Baseline'),('window','Gate and waves only'),('study','Final')]:
   if key=='window' and lo+hi!=6: continue
   table.append(f'| {label} | {title} | {summary(key,lo,hi)} |')
 for k,g in rows('navbase',0,12).items():
  b=rows('study',0,12)[k]
  assert (g['west'],g['east'])==(b['west'],b['east'])
 save(['navbase','window','study'])
 intro="""## Castle assaults after the pathfinding update

Siege won 11 of the first 12 baseline games. The goal was to give raiders time to enter the castle and give defenders a chance to respond while keeping matches close to half an hour.

* The gate takes 55% of incoming palace damage while intact, up from 40%. On a fresh castle, one uninterrupted royal engine now opens the gate on hit 12 and leaves 2,774 palace HP. It takes another 22.8 seconds to finish if nobody intervenes. The previous opening took 17 hits and left 2,034 HP. A hero attack on the gate, a repair or a second engine changes this timing.
* Royal engines arrive every 90 seconds while supplied, up from 75. The first still leaves on readiness with the necessary buildings and an active claim. Trained siege remains available between waves.
* Development takes 2,100 points, up from 2,000. Keeping three claims active needs 24:29 of research starting with the first rich harvest. Losing an active site still slows research. The other assault requirements are unchanged.

### Side-swapped matches

Each row for tuning covers the same six pairs (0–5) in both directions. Validation uses six different pairs (6–11), with settings held fixed. The final column measures median time from the first gate breaking on either side to the end of the match. Every game finished before the 45-minute cutoff.

| Lineups | Rules | Siege / regicide | West / east | Median duration | After breach |
| --- | --- | ---: | ---: | ---: | ---: |
"""+"\n".join(table)+f"""

The first change opened more opportunities for regicide, but West won 10 of 12 tuning games. Extending development moved the median closer to 30 minutes and reduced that split on the same fixtures. The validation games test how well this carried over to other lineups. These deterministic games cannot establish human win rates or map fairness.

**Dragon timing.** A team taking the first dragon at the usual time now has less of the five-minute armor effect left for the assault. Among games with a dragon kill, median time remaining when that team unlocked assault went from {remaining('navbase')} to {remaining('study')}. The buff duration and armor stay unchanged.

**Fight pacing.** All 54 standard arena times were unchanged. All eight 3v3 fights finished in 30.05–89.80 seconds.

[Match results](assault-balance.csv) use 0 for West and 1 for East. Breach and entry columns name the attacking team, and −1 means the event did not happen. Times are rounded seconds. Reproduce the final rules with `godot --headless --script balance.gd -- 0` through index 11. Run `test_stronghold.gd` for isolated castle checks and `fight_times.gd` for the arena.

"""
 p=Path('BALANCE.md')
 old=p.read_text().split('## Warrior auras',1)[1].replace('450 seconds without a winner','45 minutes without a winner').replace('SUMMARY lists wins and appearances','SUMMARY includes win methods, games with a breach, median seconds after the first breach in completed games and wins and appearances')
 p.write_text('# Crownfall balance report\n\n'+intro+'## Warrior auras'+old)
 print('\n'.join(table))
if __name__=='__main__':write()
