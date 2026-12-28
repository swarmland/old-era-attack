extends SceneTree
func _initialize():
 var saved=preload("res://bake_cache.gd").read("res://.tmp/bakes/geometry.bin")
 for key in saved.entries:
  var e=saved.entries[key]
  if e is String: continue
  var b=bytes_to_var(e[1].decompress(e[0],FileAccess.COMPRESSION_ZSTD))
  if b[0][Mesh.ARRAY_CUSTOM0]!=null or b[1]!=0: print(key," ",b[1]," ",typeof(b[0][Mesh.ARRAY_CUSTOM0])," ",Mesh.ARRAY_FORMAT_CUSTOM0," ",Mesh.ARRAY_CUSTOM_RGB_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
 quit()
