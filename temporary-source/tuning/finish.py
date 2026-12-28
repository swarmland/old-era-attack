from pathlib import Path
import csv,statistics as st,collections as c,json
d=Path('.tmp/tuning')
games=[json.loads(x[7:]) for i in range(12) for x in (d/f'after{i}').read_text().splitlines() if x.startswith('RESULT ')]
print(len(games),c.Counter(g['winner'] for g in games),c.Counter(g['method'] for g in games))
assert len(games)==24 and all(g['winner'] in [0,1] for g in games)
with open('progression-matches.csv') as f: rows=list(csv.reader(f))[:13]
for g in games[12:]:
 rows.append([g['pair'],g['swap'],g['west'],g['east'],'','','',g['seconds'],g['winner'],g['method']])
with open('progression-matches.csv','w') as f: csv.writer(f,lineterminator='\n').writerows(rows)
east=sum(g['winner'] for g in games)
siege=sum(g['method']=='siege' for g in games)
t=st.median(g['seconds'] for g in games)
extra=f"""In the additional six pairs East won {east-9} of 12 games. Across all 24 current games, West won {24-east} and East won {east}. There were {siege} sieges and {24-siege} regicides with a median duration of {int(t//60)}:{t%60:04.1f}. This small deterministic sample warrants monitoring side bias in human play.

Run `godot --headless --script balance.gd -- 0` and repeat through pair 11. Winner 0 means West and 1 means East. Blank baseline cells mark the additional fixtures.

"""
p=Path('BALANCE.md')
s=p.read_text()
p.write_text('# Crownfall balance report\n\n'+(d/'doc').read_text()+extra+'## Resurrection timing (previous build)'+s.split('## Resurrection timing',1)[1].replace('## Hero fight timing','## Hero fight timing (earlier durability pass)',1))
print(extra)
