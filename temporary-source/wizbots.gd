extends SceneTree
func _init():
 for i in 4:
  var m=preload("res://match.gd").new()
  m.Wizard.claim(m.u[2],i)
  m.Wizard.claim(m.u[6],(i+1)%4)
  for j in 9000:
   m.tick(.05)
   m.effects.clear()
   if m.winner>=0: break
  print("race ",i," vs ",(i+1)%4," winner ",m.winner," time ",m.clock)
 quit()
