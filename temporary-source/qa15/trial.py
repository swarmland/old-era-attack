from pathlib import Path
path=Path('.tmp/qa15')
for shield in [16,18,20,22,24,26,28,30]:
 (path/f's{shield}.gd').write_text(Path('shooter.gd').read_text().replace('a.barrier=STONEGUARD',f'a.barrier={shield}.'))
 (path/f'm{shield}.gd').write_text(Path('match.gd').read_text().replace('res://shooter.gd',f'res://.tmp/qa15/s{shield}.gd'))
 test=Path('fight_times.gd').read_text().split('func _initialize():')[0].replace('res://match.gd',f'res://.tmp/qa15/m{shield}.gd').replace('return [first,m.clock,winner]', 'return [first,m.clock,winner,roundi(m.u[0].hp),roundi(m.u[5].hp),m.u[5].items]')
 (path/f'f{shield}.gd').write_text(test+'''func _initialize():
 for role in [0,1,2]:
  for i in Match.Loadouts.count(role):
   if role==1 and i==2: continue
   print("RESULT ",role," ",i," ",fight([role],[1],0,true,[i,2]))
 quit()
''')
