extends SceneTree
# Load the delivered GLB directly, just as the double-click launcher would.
# Usage: godot --script tools/review_champion.gd -- art/champions/vanguard.glb
func _initialize():
 review.call_deferred()

func review():
 var args=OS.get_cmdline_user_args()
 if args.is_empty() or not FileAccess.file_exists(args[0]):
  push_error("Provide a local GLB file after --")
  quit(1)
  return
 var doc=GLTFDocument.new()
 var state=GLTFState.new()
 var result=doc.append_from_file(args[0],state)
 if result!=OK:
  push_error(error_string(result))
  quit(1)
  return
 var scene=doc.generate_scene(state)
 if not scene:
  quit(1)
  return
 var model=Node3D.new()
 root.add_child(model)
 model.add_child(scene)
 var bounds=AABB()
 var triangles=0
 for node in model.find_children("*","MeshInstance3D",true,false):
  if not node.mesh: continue
  var box=node.global_transform*node.get_aabb()
  bounds=box if not bounds.has_volume() else bounds.merge(box)
  for i in node.mesh.get_surface_count():
   var mesh=node.mesh
   triangles+=maxi(mesh.surface_get_array_index_len(i),mesh.surface_get_array_len(i))/3
   var mat=node.get_active_material(i)
   if mat is BaseMaterial3D:
    print(node.name," albedo ",map_size(mat.albedo_texture)," normal ",map_size(mat.normal_texture),
     " metallic ",map_size(mat.metallic_texture)," roughness ",map_size(mat.roughness_texture))
 for rig in model.find_children("*","Skeleton3D",true,false):
  print("Bones ",rig.get_concatenated_bone_names())
 for player in model.find_children("*","AnimationPlayer",true,false):
  print("Clips ",player.get_animation_list())
 print("Triangles ",triangles," bounds ",bounds)
 if not triangles or bounds.size.y<.001:
  quit(1)
  return
 if DisplayServer.get_name()=="headless":
  quit()
  return
 var world=preload("res://render/world.gd").new()
 root.add_child(world)
 world.view_model.visible=false
 world.veil.visible=false
 var pivot=Node3D.new()
 world.add_child(pivot)
 model.reparent(pivot,false)
 pivot.position=Vector3(-9,0,0)
 model.scale=Vector3.ONE*2.12/bounds.size.y
 var center=bounds.get_center()
 model.position=-Vector3(center.x,bounds.position.y,center.z)*model.scale.y
 var path="res://.tmp/champions/"+args[0].get_file().get_basename()
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
 var camera=world.cam
 camera.projection=Camera3D.PROJECTION_PERSPECTIVE
 camera.fov=30.
 for view in ["front","angle","back","side","detail","overhead"]:
  pivot.rotation.y={"front":0.,"angle":-.66,"back":PI,"side":PI*.5,"detail":-.25,"overhead":2.6}[view]
  var focus=pivot.position+Vector3.UP*(1.59 if view=="detail" else 1.06)
  camera.position=focus+(Vector3(0,9,7) if view=="overhead" else Vector3(0,.24,2.22 if view=="detail" else 4.57))
  camera.look_at(focus)
  for frame in 4:
   await process_frame
   RenderingServer.force_draw(false)
  if root.get_texture().get_image().save_png(path+"/"+view+".png")!=OK:
   quit(1)
   return
 print("Review frames ",ProjectSettings.globalize_path(path))
 quit()

func map_size(texture):
 return texture.get_size() if texture else Vector2.ZERO
