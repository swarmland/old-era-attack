from pathlib import Path
for name,priority in [('one','ally.blind>0'),('two','(ally.blind>0 or (ally.hp<ally.cap*.4 and afflicted(sim,ally)))'),('three','afflicted(sim,ally)')]:
 s=Path('wizard.gd').read_text().replace('and afflicted(sim,ally) and', 'and '+priority+' and').replace('elif a.hp<a.cap*.4 and gap<4','elif a.hp<a.cap*.4 and a.p.distance_to(a.goal)>4 and gap<4')
 s=s.replace('and a.p.distance_to(a.goal)>4','and a.p.distance_to(a.home)<12')
 Path('.tmp/'+name+'wizard.gd').write_text(s)
 Path('.tmp/'+name+'match.gd').write_text(Path('match.gd').read_text().replace('res://wizard.gd','res://.tmp/'+name+'wizard.gd'))
 s=Path("fight_times.gd").read_text().replace("res://match.gd","res://.tmp/"+name+"match.gd")
 Path('.tmp/'+name+'arena.gd').write_text(s[:s.index(' for pair in')]+ ' for pair in [[[0,1,2],[0,1,2]]]:\n'+s[s.index('  var left='):])
