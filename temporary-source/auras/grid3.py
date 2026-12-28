from pathlib import Path
for name,h,e,o in [('I',3,8,8),('J',3,8,6),('K',2,8,8),('L',2,8,6)]:
 d=Path('.tmp/auras')
 s=Path('warrior.gd').read_text().replace('bonus=1.06','bonus=1.0'+str(h)).replace('bonus=1.12','bonus=1.0'+str(o)).replace('(10 if ally.id','('+str(e)+' if ally.id')
 s=s.replace('target.cap*.35','target.cap*.25').replace('if unit.hp>=unit.cap','if unit.hp>=unit.cap*.5').replace('>36.:','>64.:')
 (d/(name+'warrior.gd')).write_text(s)
 (d/(name+'match.gd')).write_text(Path('match.gd').read_text().replace('res://warrior.gd','res://.tmp/auras/'+name+'warrior.gd'))
 s=Path("fight_times.gd").read_text().replace("res://match.gd","res://.tmp/auras/"+name+"match.gd")
 (d/(name+'arena.gd')).write_text(s[:s.index(' for pair in')]+ ' for pair in [[[0,1,2],[0,1,2]]]:\n'+s[s.index('  var left='):])
