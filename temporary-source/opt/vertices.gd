extends SceneTree
func _initialize():
 var saved=preload("res://bake_cache.gd").read("res://.tmp/bakes/geometry.bin")
 var before=0
 var after=0
 for key in saved.entries:
  var entry=saved.entries[key]
  if entry is String or not (key.left(-1) in preload("res://architecture.gd").BUILDINGS or key.begins_with("scaffold")): continue
  var arrays=bytes_to_var(entry[1].decompress(entry[0],FileAccess.COMPRESSION_ZSTD))[0]
  before+=arrays[Mesh.ARRAY_INDEX].size()
  after+=arrays[Mesh.ARRAY_VERTEX].size()
 print("vertices ",before," to ",after)
 quit()
