from pathlib import Path
import sys
armor,elite,cheap=map(float,sys.argv[1:])
s=Path('.tmp/army/match.base').read_text().replace('  else: d*=ARMY_PRESSURE',f'''  else:
   d*=ARMY_PRESSURE
   if a.k in Production.TROOPS and a.job!=-2:
    if a.k in ["cavalry","siege"] and Cmd.Invest.ENGINES in crowns[a.t].fort.picks: d*={elite}
    elif b.level>=25: d*={cheap}
 if a.id<Roster.SIZE and b.k in ["cavalry","siege"] and b.t<2 and b.job!=-2 and Cmd.Invest.ENGINES in crowns[b.t].fort.picks: d*={armor}''')
Path('match.gd').write_text(s)
