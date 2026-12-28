extends SceneTree
func _init():
 var m=preload("res://match.gd").new()
 for j in 7000:
  m.tick(.05)
  m.effects.clear()
  if j%20==0 and (j<205 or j>6100): print(int(m.clock)," ",m.u[0].p," ",m.u[1].p," ",m.u[4].p," ",m.u[7].hp)
  if m.winner>=0: break
 quit()
