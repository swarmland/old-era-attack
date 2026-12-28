p='hud.gd'
s=open('.tmp/tuning/'+p).read().replace('  if b.has("gate") or b.has("royal"):', '''  if b.job==-2:
   box(q.x-79,q.y-23,158,22,INK)
   label(q.x,q.y-7,"Royal siege   ·   %d"%ceili(b.hp),13,GOLD,bold,true)
  elif b.has("gate") or b.has("royal"):''').replace(' var colour=GOLD\n title_text',' var progress=f.study/sim.Fort.RESEARCH\n var colour=GOLD\n title_text')
s=s.replace('  goal_text="Siege the keep or break the gate"','''  goal_text="Gate absorbs 40% of siege damage"''').replace('   var left=sim.Fort.guards(sim,1-a.t)','   var left=sim.Fort.guards(sim,1-a.t)') 
s=s.replace('  if r==3:\n   goal_text="6   Train siege   ·   E   Target keep"','''  else:
   var gate=sim.u[foe.gate]
   title_text="Gate   ·   %d HP"%ceili(gate.hp)
   progress=gate.hp/gate.cap
  if r==3:
   title_text="Royal siege"
   progress=0.''').replace('   elif f.held==0: goal_text="Hold a rich site for royal siege"\n var progress=f.study/sim.Fort.RESEARCH','''   elif f.held==0: goal_text="Claim a rich site to resume waves"
   else:
    var eta=ceili(maxf(0.,f.next_engine-sim.clock))
    var hp=sim.Fort.engine_health(f,maxf(f.next_engine,sim.clock))
    goal_text="%d sites   ·   %d HP   ·   arrives in %ds"%[f.held,hp,eta]
    progress=1.-float(eta)/sim.Fort.WAVE''')
s=s.replace('  progress=f.study/sim.Fort.RESEARCH\n  title_text="Castle attack"','''  progress=clampf((f.alarm-sim.clock)/18.,0.,1.)
  title_text="Alarm   ·   %ds"%ceili(f.alarm-sim.clock)''').replace('  colour=Color("ffa078")','''  if sim.Fort.inside(a.t,a.p):
   if sim.Fort.living(sim,f.gate): goal_text="Defend gate   ·   %d HP"%ceili(sim.u[f.gate].hp)
   else: goal_text="Protect the King   ·   %d guards"%sim.Fort.guards(sim,a.t)
  colour=Color("ffa078")''')
s=s.replace('   else:\n    var eta=ceili','   else:\n    var eta=ceili').replace('arrives in %ds','deploys in %ds')
open(p,'w').write(s)
p='tactical_map.gd'
s=open('.tmp/tuning/'+p).read().replace('  if b.k in sim.BASES:\n   hud.box(p.x-5*s','''  if b.job==-2:
   hud.diamond(p.x,p.y,10*s,INK)
   hud.diamond(p.x,p.y,8*s,GOLD)
   hud.diamond(p.x,p.y,6*s,c)
   tag(p,"Royal siege   ·   %d / %d HP"%[ceili(b.hp),b.cap])
   continue
  if b.k in sim.BASES:
   hud.box(p.x-5*s''')
open(p,'w').write(s)
