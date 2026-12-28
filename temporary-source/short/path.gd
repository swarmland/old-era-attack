extends SceneTree
func _initialize():
 var m=preload('res://match.gd').new()
 var w=m.u[10]
 for dest in [Vector2(-23,-14),Vector2(-23,33)]:
  w.p=Vector2(-400.8553,225.4389)
  m.navigation.plan(m,w,dest)
  print(m.navigation.routes[w.id].points)
  var closest=100.
  for i in 3000:
   m.navigation.begin_turn()
   m.walk(w,dest,.05,4*m.Vale.speed(w.p))
   closest=minf(closest,w.p.distance_to(Vector2(-48,14)))
   if w.p.distance_to(dest)<3.5:break
  print("closest ",closest," end ",w.p)
 quit()
