extends SceneTree
func _initialize():
 var m=preload("res://match.gd").new()
 for i in 700:
  m.tick(.05)
  if i%20==0:
   print(int(m.clock)," ",m.u[0].p.round()," ",int(m.u[0].hp)," ",m.u[4].p.round()," ",int(m.u[4].hp)," ",m.shrine.progress)
 quit()
