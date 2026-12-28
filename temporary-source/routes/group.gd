extends SceneTree
const Match=preload("res://match.gd")
func _initialize():
 var m=Match.new()
 for id in m.u.keys():
  if id>=8: m.u.erase(id)
 var units=[]
 for j in range(-2,3): m.spawn("wall",1,Vector2(0,3.3*j))
 for j in 12: units.append(m.spawn("soldier",0,Vector2(-9-j/4,(j%4-1.5)*1.1)))
 for i in 260:
  m.navigation.begin_turn()
  m.clock+=.05
  for a in units: m.walk(a,Vector2(10,0),.05,4.)
 for a in units: print(a.p)
 print("searches ",m.navigation.searches)
 quit()
