extends RefCounted
const Cache=preload("res://sim/bake_cache.gd")

# Keep material bindings live across detail changes. A cached mesh holds
# only packed geometry, palette colours and its material slot.
static func build(world,materials):
 var sources=["res://kit.json","res://render/world.gd","res://render/kit_meshes.gd","res://render/architecture.gd","res://render/veyra.gd","res://sim/garrison.gd"]
 var signature=Cache.path("geometry-v2",sources)
 var path=signature.get_base_dir()+"/geometry.bin"
 var saved=Cache.read(path)
 if saved is Dictionary and saved.get("signature")==signature:
  for key in saved.entries:
   var entry=saved.entries[key]
   if entry is String:
    world.kit[key]=world.kit[entry]
    continue
   entry=bytes_to_var(entry[1].decompress(entry[0],FileAccess.COMPRESSION_ZSTD))
   var mesh=ArrayMesh.new()
   mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,entry[0],[],{},entry[1])
   mesh.surface_set_material(0,materials[entry[2]])
   world.kit[key]=mesh
  return
 var data=JSON.parse_string(FileAccess.get_file_as_string("res://kit.json"))
 world.build_meshes("scaffold_site",world.Architecture.new().scaffold(1,true),materials[0])
 for lifts in range(1,4): world.build_meshes("scaffold"+str(lifts),world.Architecture.new().scaffold(lifts),materials[0])
 for k in data:
  var slot=0
  if k in ["maple","tree","grove","autumn","coppice","copper","treant"]: slot=1
  elif k=="dragon": slot=2
  elif k=="peak": slot=3
  world.build_meshes(k,data[k],materials[slot])
 # Fit once per hall while baking. Keep the trusses in the existing
 # scaffold surface so construction still takes a single scaffold draw.
 for hall in world.Architecture.HALLS:
  var fit=world.Architecture.scaffold_fit(world.kit[hall+"0"].get_aabb())
  world.build_meshes("scaffold_"+hall,world.Architecture.new().scaffold(2,false,fit),materials[0])
 var entries={}
 var names={}
 for key in world.kit:
  var mesh=world.kit[key]
  var slot=materials.find(mesh.surface_get_material(0))
  if slot<0: continue
  if names.has(mesh):
   entries[key]=names[mesh]
   continue
  names[mesh]=key
  var flags=0
  if mesh.surface_get_format(0)&Mesh.ARRAY_FORMAT_CUSTOM0:
   flags=Mesh.ARRAY_CUSTOM_RGB_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
  if mesh.surface_get_format(0)&Mesh.ARRAY_FORMAT_CUSTOM1:
   flags|=Mesh.ARRAY_CUSTOM_RGB_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
  var packed=var_to_bytes([mesh.surface_get_arrays(0),flags,slot])
  entries[key]=[packed.size(),packed.compress(FileAccess.COMPRESSION_ZSTD)]
 Cache.write(path,{signature=signature,entries=entries})
