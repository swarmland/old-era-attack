extends SceneTree
func _init():
 for p in preload("res://vale.gd").EXTRA_SPRINGS:
  var m=preload("res://match.gd").new()
  var t=int(p.x>0)
  var site=m.Vale.closest(m,p)
  var crew=m.u.values().filter(func(a):return a.k=="villager" and a.t==t)
  var guards=site.guards.size()
  for id in site.guards: m.u[id].hp=0
  m.humans[m.Roster.king(t)]=true
  m.command(m.Roster.king(t),m.Cmd.GATHER,p)
  for i in 2800:
   m.navigation.begin_turn()
   m.clock+=.05
   m.Vale.refresh(m,site)
   for b in crew: m.tick_unit(b,.05)
   if i%20==0:
    m.Pop.update(m,t)
    if m.Pop.capacity(m,t)==60: break
  print(p," guards ",guards," arrival ",snappedf(m.clock,.1)," cap ",m.Pop.capacity(m,t)," workers ",crew[0].p," ",crew[1].p)
 quit()
