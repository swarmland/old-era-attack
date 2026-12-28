extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var world=preload("res://world.gd").new()
 root.add_child(world)
 var count={}
 for node in world.ground_cover:
  var size=node.mesh.surface_get_array_len(0)
  count[size]=count.get(size,0)+1
 print("patches ",world.ground_cover.size())
 for size in count:
  if size<350:print(size," ",count[size])
 quit()
