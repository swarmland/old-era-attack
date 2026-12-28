extends SceneTree
func _initialize():
 var m=preload("res://match.gd").new()
 print(m.shrine)
 for i in 2101:
  m.tick(.05)
  if i%100==0:
   print(m.clock," ",m.u[0].p," ",m.u[4].p," hp ",m.u[4].hp," ",m.shrine.progress," tasks ",m.u[0].task," ",m.u[4].task)
 quit()
