extends SceneTree
const Cache=preload("res://sim/bake_cache.gd")

func _initialize():
 var file=Cache.path("test-"+str(OS.get_process_id()),[])
 var payload={points=PackedVector3Array([Vector3.ONE,Vector3.UP]),weights=PackedByteArray([0,255])}
 Cache.write(file,payload)
 if Cache.read(file)!=payload:
  push_error("Bake did not round trip")
  quit(1)
  return
 print("PASS Packed geometry survives a cache round trip")
 var handle=FileAccess.open(file,FileAccess.READ_WRITE)
 handle.seek_end(-1)
 var last=handle.get_8()
 handle.seek_end(-1)
 handle.store_8(last^1)
 handle.close()
 var corrupt=Cache.read(file)
 Cache.write(file,[1,2])
 var restored=Cache.read(file)
 DirAccess.remove_absolute(file)
 if corrupt!=null or restored!=[1,2] or Cache.read(file)!=null:
  push_error("Cache failed to reject or replace damaged data")
  quit(1)
  return
 print("PASS Damaged and absent bakes are cache misses and can be replaced")
 quit()
