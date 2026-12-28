import glob,json,statistics as stats,csv,sys
def results(name):
 rows=[json.loads(l[7:]) for path in glob.glob('.tmp/'+name+'/*.log') for l in open(path) if l.startswith('RESULT ')]
 rows.sort(key=lambda row:(row['pair'],row['swap']))
 assert len(rows)==48 and len({(r['pair'],r['swap']) for r in rows})==48
 return rows
before=results('base')
after=results(sys.argv[1])
assert all((x['west'],x['east'])==(y['west'],y['east']) for x,y in zip(before,after))
def summary(rows):
 times=[x['seconds'] for x in rows]
 return [sum(x['winner']==i for x in rows) for i in [0,1,-1]]+[sum(x['first']==x['winner']>=0 for x in rows),sum(x['seconds']<120 for x in rows),stats.median(times),max(times),max(max(x['levels']) for x in rows),' / '.join(str(sum(x['shrines'][i] for x in rows)) for i in [0,1])]
with open('balance-results.csv','w') as f:
 w=csv.writer(f,lineterminator='\n')
 w.writerow('version pair swap tide ember winner duration_seconds first_palace_loss_seconds side_without_first_death tide_shrines ember_shrines tide_warrior_level tide_wizard_level ember_warrior_level ember_wizard_level'.split())
 for tag,rows in [('before',before),('after',after)]:
  for x in rows:
   w.writerow([tag,x['pair'],x['swap'],x['west'],x['east'],['Tide','Ember','timeout'][x['winner']],x['seconds'],x['breach'],['Tide','Ember','none'][x['first']],*x['shrines'],*x['levels']])
with open('BALANCE.md','w') as f:
 def line(*args): print(*args,file=f)
 line('''# Crownfall balance report

Godot 4.7.2 simulated 24 fixed matchups on the Sundered Vale, playing each twice with the teams swapped. The original and revised builds each played 48 games at 20 ticks per simulated second. Every game had eight bots. Times are rounded to the nearest second.

| Measure | Before | After |
| --- | ---: | ---: |''')
 for k,b,a in zip(['Tide wins','Ember wins','Unfinished after 450 seconds','Wins by the side that avoided the first hero death','Games over before royal siege at 120 seconds','Median duration (seconds)','Longest game (seconds)','Highest Warrior or Wizard level','Shrines captured by Tide / Ember'],summary(before),summary(after)):
  line('|',k,'|',b,'|',a,'|')
 line('''
## What changed

- Progression now stops at level 10. Ordinary kills grant less XP and temporary walls grant no rewards. Repeat purchases of Power or Vitality are less efficient. A visible bounty rewards ending streaks of three or more hero kills.
- Hero bots use the shop and talents. Unit processing order reverses each tick and neutral guards start at mirrored offsets. Royal siege health caps at 2,400.
- Vanguard has a shorter defensive window and a smaller Quake. Reaver gains brief protection and can regain health during Frenzy.
- Shooters deal less damage to buildings, especially at long range. Sunmark gives 15% bonus damage. Windrunner can heal a nearby teammate once every four seconds when Renewal triggers.
- Wizard bots can find trees beyond the narrow patch ahead of them. The Archon and Geomancer summons have less health. The Stormbinder has a stronger Wildling and more frequent Tempest casts.
- Elf Rangers have less range and speed. Dwarf siege and tower damage bonuses are now 30%. Elf bot Kings aim Bloom at allies they can heal.

The [game guide](README.md) lists current prices, controls and spell effects. Players taking over a bot inherit its equipment. A substitute bot does not make new purchases for a player who disconnects.

## Team wins with each race

Each entry counts the wins and appearances of teams that fielded that race in the indicated role. Roster choices are correlated. These numbers can highlight a matchup to investigate, but they cannot isolate one skill or predict results for human players.

| Role | Race | Before | After |
| --- | --- | ---: | ---: |''')
 def record(rows,i,r):
  appearances=[x['winner']==t for x in rows for t,side in enumerate(['west','east']) if int(x[side][i])==r]
  return f'{sum(appearances)} / {len(appearances)}'
 for i,role in enumerate(['Warrior','Shooter','Wizard','King']):
  for r,race in enumerate(['Human','Elf','Dwarf','Orc'][:[4,3,4,3][i]]):
   line('|',role,'|',race,'|',record(before,i,r),'|',record(after,i,r),'|')
 line('''
## Reproduce the current build

Run `godot --headless --script balance.gd` from the project root. To run just the opening matchup on both sides, append `-- 0`. Each RESULT line contains one game. The runner exits with a failure if a match reaches 450 seconds without a winner.

[Match data](balance-results.csv) includes both versions. Read each roster code as four digits in Warrior, Shooter, Wizard, King order. The races are 0 Human, 1 Elf, 2 Dwarf and 3 Orc. Tide starts west and Ember east. A first palace loss of -1 means both palaces were standing when the run stopped.

The first-death measure uses the first hero observed dead, even when a guardian dealt the last hit. Same-tick deaths are counted in slot order. The benchmark uses deterministic bot behavior, including the revised item purchases and targeting. It does not measure human aiming, coordinated wall placement, network latency or long-term win rates.''')
