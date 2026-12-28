extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 var m=g.sim
 for role in [2,3,3]:
  if g.me>=0:g.reset()
  g.pick=role
  g.start("solo",false)
  m=g.sim
  if role==3:
   for side in 2:
    for i in 32:
     var p=Vector2(7+i%4*1.5,(i/4-4)*1.5)
     m.spawn(["soldier","archer","cavalry","scout"][i%4],side,p*(1-2*side))
   g.focus=Vector2.ZERO
   g.zoom=45
  else: m.u[role].p=Vector2(-6.,.5)
  g.camera(.016)
  g.world.render(m,role,.016)
  var workers=[]
  var tree=0
  var obs=0
  for b in m.u.values():
   if b.k=="tree": tree+=1
   if b.k=="villager" and b.t==0:workers.append(b)
   if b.t==0:obs+=1
  var s=Time.get_ticks_usec()
  for i in 100: g.world.render(m,role,.016)
  print("role ",role," units ",m.u.size()," trees ",tree," observers ",obs," workers ",workers.size()," render ",(Time.get_ticks_usec()-s)/100000.)
  s=Time.get_ticks_usec()
  for i in 100:
   for u in m.u.values():g.world.sight.contains(u.p)
  print("sight ",(Time.get_ticks_usec()-s)/100000.)
 quit()
