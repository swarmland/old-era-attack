extends SceneTree
const Match=preload("res://match.gd")
func _initialize():
 var m=Match.new()
 var a=m.u[0]
 a.p=Vector2(65,6)
 for i in 200:
  m.clock+=.05
  m.walk(a,Vector2(81,2),.05,6.)
  if i%20==19: print(a.p," ",m.navigation.searches)
 quit()
