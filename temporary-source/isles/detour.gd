extends SceneTree
func _initialize():
 var m=preload("res://match.gd").new()
 var nav=m.navigation
 for t in 2:
  var grid=nav.terrain_grid(m,.6,0)
  var start=nav.cell(m.Fort.point(t,m.Fort.MUSTER))
  var target=nav.cell(Vector2(91,-171) if t==0 else Vector2(-282,-32))
  var midpoint=nav.cell(Vector2(91,-105) if t==0 else Vector2(-186,28))
  print(nav.corners(grid,grid.get_id_path(start,target)))
  grid.fill_solid_region(Rect2i(midpoint-Vector2i(6,6),Vector2i(13,13)),true)
  print(grid.is_point_solid(midpoint)," ",nav.corners(grid,grid.get_id_path(start,target)))
 quit()
