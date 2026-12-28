from pathlib import Path
import sys
d=Path('.tmp/tuning')
name=sys.argv[1]
def write(n,s):
 (d/(name+n+'.gd')).write_text(s)
def base(n):
 return (d/(n+'0.gd')).read_text()
s=base('match').replace(' a.power+=.07\n a.points',' a.power+=.035 if a.role==0 else .07\n a.points').replace('  a.items.append(Cmd.ITEMS[i-Cmd.POWER])','  if a.role==1:\n   a.hp+=220\n   a.cap+=220\n  a.items.append(Cmd.ITEMS[i-Cmd.POWER])').replace('[2850,5.6','[3200,5.6')
w=base('warrior').replace('a.frenzy=sim.clock+4.','a.frenzy=sim.clock+3.').replace('a.shield=maxf(a.shield,1.)','a.shield=maxf(a.shield,.5)').replace('a.p,7.,0.,0.,45','a.p,7.,0.,0.,45')
s=s.replace('*.25)\n fx(a.p,enemy.p','*.15)\n fx(a.p,enemy.p')
if name=='B':
 s=s.replace('a.hp+=220','a.hp+=125').replace('a.cap+=220','a.cap+=125').replace(' a.power+=.035 if a.role==0 else .07',' a.power+=.03 if a.role==0 else .07').replace('if i==Cmd.STRENGTH: a.power+=.07','if i==Cmd.STRENGTH: a.power+=.04 if a.role==0 else .07')
 w=w.replace('a.frenzy=sim.clock+3.','a.frenzy=sim.clock+2.5')
s=s.replace('res://warrior.gd','res://.tmp/tuning/'+name+'warrior.gd')
write('warrior',w)
write('match',s)
write('arena',Path('fight_times.gd').read_text().replace('res://match.gd','res://.tmp/tuning/'+name+'match.gd'))
