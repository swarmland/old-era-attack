extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var arc=preload("res://arc.gd").new()
 root.add_child(arc)
 for i in [0,2]:
  var f=FileAccess.open("res://.tmp/relics/hand%d.bin"%i,FileAccess.WRITE)
  var data=arc.props[i].mesh.surface_get_arrays(0)
  for j in data[Mesh.ARRAY_INDEX]:
   var v=data[Mesh.ARRAY_VERTEX][j]
   var c=data[Mesh.ARRAY_COLOR][j]
   for k in [v.x,v.y,v.z,c.r,c.g,c.b,c.a]: f.store_float(k)
  f.close()
 quit()
