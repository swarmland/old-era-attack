extends SceneTree
func _initialize():
 var m=preload("res://match.gd").new()
 for step in 1800:
  m.tick(.05)
  if step%100==99:
   for id in [0,4]:
    var a=m.u[id]
    print(step," ",id," ",a.p," gap ",a.p.distance_to(m.shrine.p)," hp ",a.hp," cd ",a.cd)
 quit()
