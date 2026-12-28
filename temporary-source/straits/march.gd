extends SceneTree
func _initialize():
 for t in 2:
  var m=preload("res://match.gd").new()
  var e=m.spawn("siege",t,m.Fort.point(t,m.Fort.MUSTER))
  var goal=m.Fort.point(1-t,m.Fort.KEEP)
  m.crowns[t].fort.ready=true
  var wet=false
  var bridges=0.
  for step in 12000:
   m.navigation.begin_turn()
   m.walk(e,goal,.05,2.*m.Vale.speed(e.p))
   if not m.Vale.Isles.walkable(e.p): wet=true
   if m.Vale.Isles.bridge(e.p): bridges+=.05
   m.clock+=.05
   if e.p.distance_to(goal)<=19.7: break
  print("MARCH ",t," secs ",m.clock," deck ",bridges," wet ",wet," searches ",m.navigation.searches," end ",e.p," distance ",e.p.distance_to(goal))
 quit()
