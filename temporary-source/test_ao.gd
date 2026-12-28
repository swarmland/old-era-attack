extends SceneTree
func _initialize():
 for n in ["lionguard","dawnwatch","sunforge","vanguard","stonewarden","horse","wizard"]:
  var s=GLTFState.new()
  var d=GLTFDocument.new()
  d.append_from_file("res://art/champions/"+n+".glb",s)
  var scene=d.generate_scene(s)
  var mesh=scene.find_children("*","MeshInstance3D",true,false)[0].mesh
  for i in mesh.get_surface_count():
   var arrays=mesh.surface_get_arrays(i)
   print(n," ",i," ",arrays[0].size()," ",arrays[0][0]," ",mesh.surface_get_format(i))
  scene.free()
 quit()
