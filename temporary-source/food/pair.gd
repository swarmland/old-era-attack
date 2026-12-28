extends SceneTree
func _initialize():
 var m=preload("res://match.gd").new()
 m.Bots.draft(m,0)
 for i in 17500:
  m.tick(.05)
  m.effects.clear()
  if i in [300,600,1200] or i%1500==0 or m.winner>=0:
   for t in 2:
    var c=m.crowns[t]
    var x=c.town
    var jobs=[]
    for b in m.u.values():
     if b.k=="villager" and b.t==t: jobs.append(str(m.u[b.job].k if m.u.has(b.job) else "idle")+("+" if b.cargo else ""))
    print(roundi(m.clock)," t",t," n",m.Pop.census(m,t),"/",m.Pop.capacity(m,t)," idle",x.idle," food",x.food," delivered",x.delivered," lost",x.losses," bank",m.banks[t]," held",c.fort.held," study",int(c.fort.study)," ",jobs)
  if m.winner>=0: break
 quit()
