p="match.gd"
s=open(p).read().replace('const Shooter=', 'const Warrior=preload("res://warrior.gd")\nconst Shooter=')
s=s.replace(' ["Cleave","Charge","Iron skin","Quake"],',' Warrior.SKILLS[0],').replace('[["Siphon","Vault","War cry","Sunfall"],','[Warrior.SKILLS[1],').replace('TIMES = [[4,5,12,16],','TIMES = [Warrior.TIMES[0],')
s=s.replace('  burst(caster,strike.p','  if strike.has("slow"):\n   Warrior.pulse(self,caster,strike.p,strike.r,strike.damage,strike.slow,strike.bonus)\n   continue\n  burst(caster,strike.p')
s=s.replace(' if k=="shooter": Shooter.setup(a)',' if k=="warrior": Warrior.setup(a)\n if k=="shooter": Shooter.setup(a)')
s=s.replace('  b.mark_end=0.','  b.mark_end=0.\n  b.slow_until=0.\n  if b.k=="warrior": Warrior.reset(b)')
start=s.index('  0:\n   match i:',s.index('func command'))
s=s[:start]+'  0: return Warrior.cast(self,a,i,q,rad)\n'+s[s.index('  1:\n   match i:',start):]
s=s.replace('   a.return_cd=maxf','   if a.role==0 and a.expires<=clock: a.momentum=0\n   a.return_cd=maxf')
s=s.replace('  if player and a.role in [1,2]:','  if a.get("slow_until",0.)>clock: speed*=.6\n  if player and a.role in [1,2]:')
s=s.replace('    if a.role==0 and gap<3: command(a.id,0,enemy.p)','''    if a.role==0:
     if gap<3 and (a.momentum==3 or a.hp<a.cap*.5 or solid(enemy)): command(a.id,0,enemy.p)
     if gap<4 and (a.hp<a.cap*.65 or a.lineage==Warrior.Race.ORC): command(a.id,2,a.p)
     if gap<3 and enemy.id<8: command(a.id,3,enemy.p)
     if not runner and gap>5 and gap<Warrior.RUSH[a.lineage] and enemy.id<8:
      command(a.id,1,enemy.p)
      gap=a.p.distance_to(enemy.p)-enemy.r
    if enemy.hp<=0: continue''')
s=s.replace('    fx(a.p,enemy.p,Color("ffc560")','    if a.k=="warrior":\n     Warrior.hit(self,a,enemy)\n     if a.frenzy>clock: a.wait*=.5\n    fx(a.p,enemy.p,Color("ffc560")')
open(p,'w').write(s)
p="game.gd"
s=open(p).read().replace("var shooter_race=0","var shooter_race=0\nvar warrior_race=0").replace('alt,shooter_race if pick==1 else race','alt,[warrior_race,shooter_race,0,race][pick]')
s=s.replace(' if pick==1: sim.Shooter',' if pick==0: sim.Warrior.claim(sim.u[side*4],warrior_race)\n if pick==1: sim.Shooter').replace('or choice not in [0,1,2]:','or choice<0 or choice> (3 if slot%4==0 else 2):')
s=s.replace(' if slot%4==1:\n  var a=sim.u[slot]',''' if slot%4==0:
  var warrior=sim.u[slot]
  if not sim.Warrior.claim(warrior,choice) and warrior.lineage!=choice:
   sim.note(warrior,"Inherited "+sim.Warrior.TITLES[warrior.lineage]+" Warrior")
 if slot%4==1:
  var a=sim.u[slot]''')
open(p,'w').write(s)
