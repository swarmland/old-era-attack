extends SceneTree
func _init():
 var m=preload("res://match.gd").new()
 var w=m.u[10]
 var site=m.spawn("stable",0,Vector2(-413,254))
 m.spawn("armory",0,Vector2(-409,222))
 w.p=Vector2(-413,230.16)
 var n=m.navigation
 n.plan(m,w,site.p)
 var grid=n.grids.values()[0]
 var a=n.nearest(grid,w.p,site.p)
 var b=n.nearest(grid,site.p,w.p)
 print(a,b,n.routes)
 for y in range(144,176):
  var line=""
  for x in range(-292,-255):
   var j=Vector2i(x,y)
   line+="A" if j==a else ("B" if j==b else ("#" if grid.is_point_solid(j) else "."))
  print(line)
 grid.jumping_enabled=false
 print(grid.get_id_path(a,b))
 quit()
