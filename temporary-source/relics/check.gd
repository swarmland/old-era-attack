extends SceneTree
func _initialize():
 var doc=GLTFDocument.new()
 var state=GLTFState.new()
 print(doc.append_from_file("res://art/armory/arc-carbine.glb",state))
 var scene=doc.generate_scene(state)
 scene.print_tree()
 var mesh=scene.find_children("*","MeshInstance3D",true,false)[0].mesh
 var mat=mesh.surface_get_material(0)
 print(mesh.get_aabb(),mat,mat.albedo_texture,mat.normal_texture,mat.roughness_texture,mat.metallic_texture,mesh.surface_get_arrays(0)[Mesh.ARRAY_TANGENT]!=null)
 scene.free()
 quit()
