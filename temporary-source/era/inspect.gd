extends SceneTree
func _initialize():
 var doc=GLTFDocument.new()
 var state=GLTFState.new()
 print("Result ",doc.append_from_file("res://art/champions/vanguard.glb",state))
 var scene=doc.generate_scene(state)
 var mat=scene.find_children("*","MeshInstance3D",true,false)[0].mesh.surface_get_material(0)
 for tex in [mat.albedo_texture,mat.normal_texture,mat.metallic_texture]:
  print(tex.get_class()," ",tex.get_size()," ",tex.get_image().get_format()," ",tex.get_image().has_mipmaps()," index ",state.get_images().find(tex))
 print(state.json.materials[0])
 scene.free()
 quit()
