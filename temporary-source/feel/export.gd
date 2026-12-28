extends SceneTree
func _initialize():
 var world=preload("res://world.gd").new()
 var data=JSON.parse_string(FileAccess.get_file_as_string("res://kit.json"))
 var paint=ShaderMaterial.new()
 paint.shader=preload("res://enamel.gdshader")
 print("Uniforms ",paint.shader.get_shader_uniform_list().size())
 for i in range(1,4): world.build_meshes("scaffold"+str(i),world.Architecture.new().scaffold(i),paint)
 world.build_meshes("armory",data.armory,paint)
 for key in range(4):
  var node=MeshInstance3D.new()
  node.mesh=world.kit.armory0
  world.Architecture.construction(node,{progress=[.19,.42,.72,1.][key],blueprint="armory"},world.kit,3)
  if node.material_override: print("course ",node.material_override.get_shader_parameter("course"))
  var f=FileAccess.open("res://.tmp/feel/after"+str(key)+".bin",FileAccess.WRITE)
  for part in [node]+node.get_children():
   if not part.visible: continue
   var source=part.mesh
   var tr=node.transform if part==node else node.transform*part.transform
   var arrays=source.surface_get_arrays(0)
   var coords=PackedFloat32Array()
   var ix=arrays[Mesh.ARRAY_INDEX]
   for i in ix if ix!=null else range(arrays[0].size()):
    var p=tr*arrays[0][i]
    var n=arrays[1][i]
    var c=arrays[Mesh.ARRAY_COLOR][i]
    if part==node and node.material_override: c.a=-c.a-1.
    var uv=arrays[Mesh.ARRAY_TEX_UV2][i]
    var fuv=arrays[Mesh.ARRAY_TEX_UV][i] if arrays[Mesh.ARRAY_TEX_UV]!=null else Vector2.ZERO
    coords.append_array(PackedFloat32Array([p.x,p.y,p.z,n.x,n.y,n.z,c.r,c.g,c.b,c.a,uv.x,uv.y,fuv.x,fuv.y]))
   f.store_buffer(coords.to_byte_array())
  node.free()
  print(key," ",f.get_position()/168)
 for orphan in Node.get_orphan_node_ids():
  var n=instance_from_id(orphan)
  if is_instance_valid(n) and n!=world and n.get_parent()==null: n.free()
 world.free()
 quit()
