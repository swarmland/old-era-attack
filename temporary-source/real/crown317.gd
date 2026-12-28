extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var w=preload("res://world.gd").new()
 root.add_child(w)
 for role in ["soldier","archer","horse"]:
  var scene=preload("res://champion.gd").load_actor(w,role)
  var mesh=scene.find_children("*","MeshInstance3D",true,false)[0].mesh
  var pts=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
  print(role," ",mesh.get_aabb())
  for h in range(15,22):
   var patch=AABB()
   var n=0
   for pt in pts:
    if floori(pt.y*10.)!=h: continue
    if n==0: patch.position=pt
    patch=patch.expand(pt)
    n+=1
   if n: print(h," ",n," ",patch)
  scene.free()
 w.free()
 quit()
