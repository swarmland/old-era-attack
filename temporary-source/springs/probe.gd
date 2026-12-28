extends SceneTree
func _init():
 var m=preload("res://match.gd").new()
 var grid=m.navigation.make_grid(m,.6,1,false)
 for p in [Vector2(-225,176),Vector2(-212,165),Vector2(-209,148),Vector2(250,-100),Vector2(256,-99),Vector2(258,-104),Vector2(245,-105),Vector2(227,-87),Vector2(242,-87),Vector2(-144,42),Vector2(139,-52),Vector2(-326,-5),Vector2(73,-312),Vector2(65,-291)]:
  var d=INF
  for b in m.u.values(): d=minf(d,b.p.distance_to(p))
  var origin=m.Fort.point(int(p.x>0),m.Fort.MUSTER)
  var path=grid.get_id_path(m.navigation.nearest(grid,origin,p),m.navigation.nearest(grid,p,origin))
  var length=0.
  for i in range(1,path.size()): length+=Vector2(path[i]-path[i-1]).length()*m.navigation.CELL
  print(p,' region ',m.Vale.Isles.region(p),'  clearance ',int(d),' route ',roundi(length),' trail ',m.Vale.speed(p))
 quit()
