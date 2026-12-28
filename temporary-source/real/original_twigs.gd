extends SceneTree
func _initialize():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 await process_frame
 var data=JSON.parse_string(FileAccess.get_file_as_string("res://kit.json"))
 var original=load("res://.tmp/real/before220/world.gd").new()
 root.add_child(original)
 for key in ["tree","maple","coppice","copper"]:
  original.build_meshes(key,data[key],null)
  var arrays=original.kit[key+"2"].surface_get_arrays(0)
  var uv=arrays[Mesh.ARRAY_TEX_UV]
  var points=arrays[Mesh.ARRAY_VERTEX]
  var indices=arrays[Mesh.ARRAY_INDEX]
  var aspects=[]
  var areas=[]
  for i in range(0,indices.size(),3):
   var a=indices[i]
   var b=indices[i+1]
   var c=indices[i+2]
   if uv[a].x<0.: continue
   var ab=points[b]-points[a]
   var bc=points[c]-points[b]
   var ca=points[a]-points[c]
   var twice=ab.cross(bc).length()
   areas.append(twice*.5)
   aspects.append(maxf(ab.length_squared(),maxf(bc.length_squared(),ca.length_squared()))/maxf(twice,.00001))
  aspects.sort()
  print(key," triangles ",aspects.size()," area ",areas.reduce(func(a,b):return a+b)," aspect p95 ",aspects[int(.95*aspects.size())]," p99 ",aspects[int(.99*aspects.size())]," max ",aspects[-1])
 original.queue_free()
 g.queue_free()
 await process_frame
 quit()
