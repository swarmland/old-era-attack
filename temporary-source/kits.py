p='match.gd'
s=open(p).read().replace('const TIMES','''const ALTERNATE = [["Siphon","Vault","War cry","Sunfall"],[],["Bloom","Spark","Elder oak","Bastion"],[]]
const TIMES''').replace('points=0','points=0,alt=false')
s=s.replace('    0: burst(a,a.p,4+rad,72)','''    0:
     burst(a,a.p,4+rad,52 if a.alt else 72)
     if a.alt: a.hp=minf(a.cap,a.hp+36)''').replace('for j in 18: walk','for j in (26 if a.alt else 18): walk').replace('    2: a.shield=5','''    2:
     if a.alt:
      for b in u.values():
       if b.t==a.t and b.p.distance_to(a.p)<8:
        b.boost=4
        b.shield=2
      fx(a.p,a.p,Color.GOLD,8)
     else: a.shield=5''').replace('burst(a,a.p,8+rad,132)','burst(a,q if a.alt else a.p,(4 if a.alt else 8)+rad,132)')
s=s.replace('burst(a,q,5+rad,85,true)','burst(a,q,(8 if a.alt else 5)+rad,60 if a.alt else 85,true)').replace('burst(a,q,5+rad,78)','burst(a,q,(2.5 if a.alt else 5)+rad,115 if a.alt else 78)').replace('spawn("treant",a.t,tree.p).life=38','''var ally = spawn("treant",a.t,tree.p)
     ally.life=22 if a.alt else 38
     if a.alt:
      ally.cap=450
      ally.hp=450''').replace('for j in [-1,0,1]:','for j in ([-2,-1,0,1,2] if a.alt else [-1,0,1]):').replace('spawn("wall",a.t,at).life=10','spawn("wall",a.t,at).life=7 if a.alt else 10')
open(p,'w').write(s)
p='game.gd'
s=open(p).read().replace('var pick = 0','var pick = 0\nvar alt = false').replace('request_slot.rpc_id(1,pick+side*4)','request_slot.rpc_id(1,pick+side*4,alt)').replace('func request_slot(slot:int):','func request_slot(slot:int,alternate:bool):').replace(' sim.humans[slot]=true',' sim.humans[slot]=true\n sim.u[slot].alt=alternate').replace(' me=slot',' me=slot\n sim.u[slot].alt=alt')
open(p,'w').write(s)
p='hud.gd'
s=open(p).read().replace('  if i<4: game.pick=i','''  if i in [9,10]: game.alt=i==10
  elif i<4:
   game.pick=i
   game.alt=false''').replace(' var x = size.x-358',''' if game.pick in [0,2]:
  var names = ["Vanguard","Sun knight"] if game.pick==0 else ["Grove sage","Archon"]
  var skills = game.sim.ALTERNATE if game.alt else game.sim.SKILLS
  box(566,size.y-146,422,112,INK)
  for i in 2: button(580+i*201,size.y-132,193,45,i+9,names[i],game.alt==(i==1))
  label(777,size.y-54,"   /   ".join(skills[game.pick]),16,IVORY,body,true)
 var x = size.x-358''').replace('sim.SKILLS[r][j]','(sim.ALTERNATE if a.alt and r in [0,2] else sim.SKILLS)[r][j]').replace(' if r==3:\n  box(18',''' if sim.clock>115 and fmod(sim.clock+5,40)<10:
  box(mid-153,84,306,34,INK)
  label(mid,108,"ROYAL SIEGE   /   Reinforcements",16,GOLD,bold,true)
 if r==3:
  box(18''')
open(p,'w').write(s)
