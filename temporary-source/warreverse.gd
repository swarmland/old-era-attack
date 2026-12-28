extends SceneTree
func _init():
 for i in 4:
  var m=preload("res://match.gd").new()
  m.Warrior.claim(m.u[0],i)
  m.Warrior.claim(m.u[4],(i+3)%4)
  for j in 9000:
   m.tick(.05)
   m.effects.clear()
   if m.winner>=0: break
  print("race ",i," vs ",(i+3)%4," winner ",m.winner," time ",m.clock)
 quit()
