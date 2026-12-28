from score import *
assert len(new)==len(trial)==len(base)==12
def clock(s):
 return '%d:%02d'%(s//60,s%60)+('.5' if s%1 else '')
def table(rows,label):
 t=[x['seconds'] for x in rows]
 assert all(x['winner'] in [0,1] for x in rows)
 siege=sum(x['method']=='siege' for x in rows)
 tide=sum(x['winner']==0 for x in rows)
 return f"| {label} | {clock(st.median(t))} | {clock(min(t))}–{clock(max(t))} | {siege} / {len(t)-siege} | {tide} / {len(t)-tide} |"
for row in trial:
 prev=next(x for x in base if x['pair']==row['pair'] and x['swap']==row['swap'])
 assert all(prev[k]==row[k] for k in ['east','west','dragons','assault'])
text=f"""## Siege and courtyard balance

The previous village economy tests produced one siege victory in 12 games. Royal guards now have 340 HP each, up from 260. Siege engines get a bonus for repeated hits on an exposed keep. Each engine starts at normal damage and gains 25 percentage points per hit up to +75%. A gap of more than three seconds resets that engine. The gate still diverts 40% while intact. The hit that breaks it earns no bonus.

[Match records](castle-balance.csv) compare the archived village runs with new simulations on the same six lineup pairs. Each pair played once from each side. Another six pairs tested the revision separately. All games ran at 20 Hz and finished before the 45-minute limit.

| Games | Median | Range | Siege / regicide | Tide / Ember |
| --- | ---: | ---: | ---: | ---: |
{table(base,'Previous, pairs 0–5')}
{table(trial,'Revised, pairs 0–5')}
{table(new,'Revised, pairs 6–11')}
{table(trial+new,'All revised games')}

In the matched games, assault unlock times and dragon captures were unchanged. Pair 1’s first game ended with Ember killing the King while its own keep had 99 HP left. In pair 4’s first game, Tide won by siege without a hero entering the courtyard. The two changes were tested together. The results cannot isolate their individual effects or predict human win rates.

Run `godot --headless --script balance.gd -- 0` with indices 0 through 11 for both sides of each pair. Run `godot --headless --script test_stronghold.gd` for guard clearance, damage progression, interruption and gate spillover. In the CSV, west is Tide (0), east is Ember (1). Breach and entry times refer to attacks by that side. A value of -1 means the event was never observed. Keep HP is the defending side’s remaining health at victory, rounded to an integer and unavailable for archived matches.

"""
s=open('BALANCE.md').read()
open('BALANCE.md','w').write(s[:s.index('## ')]+text+s[s.index('## Village growth'):])
