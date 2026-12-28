extends SceneTree
const Match=preload("res://match.gd")
func _initialize():
 for kind in ["wall","grove","pocket","ridge","gate"]:
  var m=Match.new()
  var a=m.u[0]
  a.p=Vector2(-10,0)
  var goal=Vector2(10,0)
  match kind:
   "wall","pocket":
    for j in range(-2,3): m.spawn("wall",1,Vector2(0,3.3*j))
    if kind=="pocket":
     for j in range(1,3):
      for side in [-1,1]: m.spawn("wall",1,Vector2(-3.3*j,6.6*side))
   "grove":
    a.p=Vector2(-50,16)
    goal=Vector2(-28,16)
   "ridge":
    a.p=Vector2(-20,-55)
    goal=Vector2(-8,-55)
   "gate":
    a.p=Vector2(-65,6)
    goal=Vector2(-81,2)
  var steps=0
  while steps<200 and a.p.distance_to(goal)>.3:
   m.clock+=.05
   m.walk(a,goal,.05,6.)
   steps+=1
   if steps%10==0 and kind=="ridge": print(a.p, " ",m.navigation.searches," ",m.navigation.routes.get(0,{}).get("next"))
  print(m.navigation.searches," ",kind," ",steps," ",a.p," remaining ",a.p.distance_to(goal))
 quit()
