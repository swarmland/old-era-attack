extends SceneTree
func _initialize():
 var world=preload("res://world.gd").new()
 var data=JSON.parse_string(FileAccess.get_file_as_string("res://kit.json"))
 var paint=ShaderMaterial.new()
 paint.shader=preload("res://enamel.gdshader")
 print("Uniforms ",paint.shader.get_shader_uniform_list().size())
 for key in ["armory","stable","academy","palace","tower","curtain","farm"]:
  world.build_meshes(key,data[key],paint)
  var mesh=world.kit[key+"0"]
  var f=FileAccess.open("res://.tmp/buildings/"+OS.get_cmdline_user_args()[0]+key+".bin",FileAccess.WRITE)
  for source in [mesh,preload("res://parapet.gd").new().build(paint,true)] if key=="tower" else [mesh]:
   var arrays=source.surface_get_arrays(0)
   var coords=PackedFloat32Array()
   var ix=arrays[Mesh.ARRAY_INDEX]
   for i in ix if ix!=null else range(arrays[0].size()):
    var p=arrays[0][i]
    var n=arrays[1][i]
    var c=arrays[Mesh.ARRAY_COLOR][i]
    var uv=arrays[Mesh.ARRAY_TEX_UV2][i]
    var fuv=arrays[Mesh.ARRAY_TEX_UV][i] if arrays[Mesh.ARRAY_TEX_UV]!=null else Vector2.ZERO
    coords.append_array(PackedFloat32Array([p.x,p.y,p.z,n.x,n.y,n.z,c.r,c.g,c.b,c.a,uv.x,uv.y,fuv.x,fuv.y]))
   f.store_buffer(coords.to_byte_array())
  print(key," ",f.get_position()/168)
 for orphan in Node.get_orphan_node_ids():
  var n=instance_from_id(orphan)
  if is_instance_valid(n) and n!=world and n.get_parent()==null: n.free()
 world.free()
 quit()
