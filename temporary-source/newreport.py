from matrix import *
from pathlib import Path
old=read('npcset')
control=read('ctrlbefore')
new=read('tune'+sys.argv[1])
after=read('ctrl'+sys.argv[1])
def pair(d,field):
 if field=='winner': a,b=[sum(x['winner']==t for x in d) for t in range(2)]
 else: a,b=list(map(sum,zip(*(x[field] for x in d))))
 return f'{a} / {b}'
def med(d):
 return statistics.median(x['seconds'] for x in d)
def first(d):
 return sum(x['first']==x['winner'] for x in d)
s='''## King and Shooter balance

I reran the 48 mixed-lineup games and added 48 games where only one role changes. For each comparison, the same lineups play once from each side. The [192 game records](role-balance.csv) include both builds. Results describe these deterministic bots. They do not estimate human win rates.

### Gameplay changes

- Windrunner can reach a wounded teammate from 15 m away, up from 9 m. Renewal heals that teammate for 35 HP every 3 seconds, up from 25 every 4 seconds. It still restores 25 HP to the Windrunner on each activation.
- Sunmark grants 12% extra team damage for four seconds, down from 15%.
- Muster gives the two newly summoned Vanguard 1.5 seconds of protection. Existing allies still get four seconds. A trial with four seconds for reinforcements and shorter Ranger range overshot the goal. Human Kings won 26 of 32 mixed games in that trial.
- Royal Bloom restores 50 HP and grants three seconds of haste, down from 65 HP and five seconds. Ranger range is unchanged.
'''
if sys.argv[1]=='3':
 s+='- Bot Warriors start moving toward the first shrine at 0:02 instead of 0:08. The shrine still opens at 0:15. Later rotations are unchanged.\n'
s+='''
### Team wins by role and race

In the control games both lineups are identical except for the role under test. Each race appears 16 times in that role. The mixed games change several roles together, so a result can reflect a teammate or matchup.

| Role | Race | Mixed before | Mixed after | Control before | Control after |
| --- | --- | ---: | ---: | ---: | ---: |
'''
for i,role in enumerate(['Warrior','Shooter','Wizard','King']):
 for r,race in enumerate(['Human','Elf','Dwarf','Orc']):
  if i in [1,3] and r==3: continue
  cells=[role,race,appearances(old,i,r),appearances(new,i,r)]
  for d in [control,after]:
   cells.append(appearances([x for x in d if x['west'][i]!=x['east'][i]],i,r) if i in [1,3] else '—')
  s+='| '+' | '.join(cells)+' |\n'
s+='''
### Side advantage and pacing

| Games | Tide / Ember wins | Tide / Ember shrines | Wins avoiding first death | Median seconds |
| --- | ---: | ---: | ---: | ---: |
'''
for label,d in [('Mixed before',old),('Mixed after',new),('Control before',control),('Control after',after)]:
 s+=f'| {label} | {pair(d,"winner")} | {pair(d,"shrines")} | {first(d)} / 48 | {med(d)} |\n'
s+='\n'
p=Path('BALANCE.md')
p.write_text('# Crownfall balance report\n\n'+s+sys.argv[2]+'\n\n## Neutral guardians'+p.read_text().split('## Neutral guardians',1)[1])
