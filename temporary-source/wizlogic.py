p='match.gd'
s=open(p).read().replace('const Warrior=', 'const Wizard=preload("res://wizard.gd")\nconst Warrior=').replace(' ["Mend","Nova","Awaken","Rampart"],',' Wizard.SKILLS[0],').replace('const ALTERNATE = [Warrior.SKILLS[1],[],["Bloom","Spark","Elder oak","Bastion"],[]]\n','').replace('[5,4,12,9],','Wizard.TIMES[0],').replace(',alt=false,',',')
s=s.replace('  if strike.has("slow"):', '  if strike.has("school"):\n   Wizard.resolve(self,caster,strike)\n   continue\n  if strike.has("slow"):')
s=s.replace(' if k=="warrior": Warrior.setup(a)',' if k=="wizard": Wizard.setup(a)\n if k=="warrior": Warrior.setup(a)')
s=s.replace('func hurt(a,b,d):\n','func hurt(a,b,d):\n if a.has("summoner"): a=u[a.summoner]\n')
i=s.index('  2:\n   if a.mana<20:')
s=s[:i]+'''  2: return Wizard.cast(self,a,i,q,rad)
'''+s[s.index('  3:\n   match i:',i):]
s=s.replace('    var before=enemy.hp','''    var before=enemy.hp
    if a.k=="wizard" and not solid(enemy) and a.mana<100:
     a.mana=minf(100,a.mana+Wizard.REFUND)
     a.refund_until=clock+.45''')
s=s.replace('    if a.role==2: command(a.id,0,a.p) if a.hp<a.cap*.55 else command(a.id,1,enemy.p)','''    if a.role==2:
     if a.cd[2]<=0 and a.mana>=60 and enemy.id<8:
      var site=Wizard.summon_site(self,a,a.p+a.p.direction_to(enemy.p)*3.)
      if not site.is_empty(): command(a.id,2,site.p)
     if a.hp<a.cap*.55 and a.cd[0]<=0: command(a.id,0,a.p)
     else: command(a.id,1,enemy.p)''')
open(p,'w').write(s)
p='game.gd'
s=open(p).read().replace('var alt = false','var wizard_race=0').replace('side*4,alt,[warrior_race,shooter_race,0,race]', 'side*4,[warrior_race,shooter_race,wizard_race,race]').replace(' if pick==0: sim.Warrior',' if pick==2: sim.Wizard.claim(sim.u[side*4+2],wizard_race)\n if pick==0: sim.Warrior').replace(' sim.u[slot].alt=alt\n','').replace('slot:int,alternate:bool,choice:int','slot:int,choice:int').replace('3 if slot%4==0 else 2','3 if slot%4 in [0,2] else 2').replace(' sim.u[slot].alt=alternate\n','')
s=s.replace(' if slot%4==3: sim.claim_crown',''' if slot%4==2:
  var mage=sim.u[slot]
  if not sim.Wizard.claim(mage,choice) and mage.lineage!=choice:
   sim.note(mage,"Inherited "+sim.Wizard.TITLES[mage.lineage]+" Wizard")
 if slot%4==3: sim.claim_crown''')
s=s.replace(' if mode=="host" and peers.has(peer): sim.command(peers[peer],i,p)',''' if mode=="host" and peers.has(peer): local_command(peers[peer],i,p)

func local_command(id,i,p):
 var first=sim.effects.size()
 sim.command(id,i,p)
 if mode=="host": pending.append_array(sim.effects.slice(first))''').replace(' else: sim.command(me,i,p)',' else: local_command(me,i,p)')
s=s.replace('  if i>=0: issue(', '  if i==0 and e.shift_pressed and me%4==2: issue(0,sim.u[me].p)\n  elif i>=0: issue(')
open(p,'w').write(s)
