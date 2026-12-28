from pathlib import Path
for name,h,e,o in [('A',4,6,8),('B',5,4,6),('C',3,5,9),('D',4,3,6)]:
 d=Path('.tmp/auras')
 s=Path('warrior.gd').read_text().replace('bonus=1.06','bonus=1.0'+str(h)).replace('bonus=1.12','bonus=1.0'+str(o)).replace('(10 if ally.id','('+str(e)+' if ally.id')
 (d/(name+'warrior.gd')).write_text(s)
 (d/(name+'match.gd')).write_text(Path('match.gd').read_text().replace('res://warrior.gd','res://.tmp/auras/'+name+'warrior.gd'))
 s=Path("fight_times.gd").read_text().replace("res://match.gd","res://.tmp/auras/"+name+"match.gd")
 (d/(name+'arena.gd')).write_text(s[:s.index(' for pair in')]+ ' for pair in [[[0,1,2],[0,1,2]]]:\n'+s[s.index('  var left='):])
