extends RefCounted

# Cache numeric data only. No resource paths, scripts or serialized objects
# are loaded from the cache. A failed write never prevents a cold start.
const ROOT="user://bakes/"

static func path(key,inputs):
 var folder="res://.tmp/bakes/" if OS.has_feature("editor") else ROOT
 var version=Engine.get_version_info().hex
 for input in inputs:
  # Export templates may remap script sources. Use the compiled constants
  # passed by the caller when those files aren't readable as source.
  if FileAccess.file_exists(input): key+=FileAccess.get_sha256(input)
 return folder+key.left(8)+"-"+str(version)+"-"+key.sha256_text()+".bin"

static func read(file):
 if not FileAccess.file_exists(file): return null
 var source=FileAccess.open(file,FileAccess.READ)
 if not source or source.get_length()<36 or source.get_length()>256*1024*1024: return null
 var digest=source.get_buffer(32)
 var data=source.get_buffer(source.get_length()-32)
 if checksum(data)!=digest: return null
 return bytes_to_var(data)

static func checksum(data):
 var hash_ctx=HashingContext.new()
 hash_ctx.start(HashingContext.HASH_SHA256)
 hash_ctx.update(data)
 return hash_ctx.finish()

static func write(file,value):
 if DirAccess.make_dir_recursive_absolute(file.get_base_dir())!=OK: return
 var temp=file+"."+str(OS.get_process_id())+".part"
 var sink=FileAccess.open(temp,FileAccess.WRITE)
 if not sink: return
 var data=var_to_bytes(value)
 var success=sink.store_buffer(checksum(data)) and sink.store_buffer(data)
 sink.close()
 if not success or DirAccess.rename_absolute(temp,file)!=OK: DirAccess.remove_absolute(temp)
