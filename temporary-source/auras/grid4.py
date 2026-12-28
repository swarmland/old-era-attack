from pathlib import Path
for name,h,e,o in [('M',6,8,8),('N',8,8,8),('O',5,8,8),('P',7,8,8)]:
 d=Path('.tmp/auras')
 s=Path('warrior.gd').read_text().replace('bonus=1.06','bonus=1.0'+str(h)).replace('bonus=1.12','bonus=1.0'+str(o)).replace('(10 if ally.id','('+str(e)+' if ally.id')
 s=s.replace('HUMAN and leader.p','HUMAN and target.hp>target.cap*.5 and leader.p').replace('target.cap*.35','target.cap*.25').replace('if unit.hp>=unit.cap','if unit.hp>=unit.cap*.5').replace('>36.:','>64.:')
 (d/(name+'warrior.gd')).write_text(s)
 (d/(name+'match.gd')).write_text(Path('match.gd').read_text().replace('res://warrior.gd','res://.tmp/auras/'+name+'warrior.gd'))
 s=Path("fight_times.gd").read_text().replace("res://match.gd","res://.tmp/auras/"+name+"match.gd")
 (d/(name+'arena.gd')).write_text(s[:s.index(' for pair in')]+ ' for pair in [[[0,1,2],[0,1,2]]]:\n'+s[s.index('  var left='):])
