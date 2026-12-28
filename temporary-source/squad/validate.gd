extends SceneTree
func _initialize():
 var pilot=preload("res://.tmp/squad/debug.gd").new()
 for s in [0,240,1100,2160,2390,2700]:
  var batch=JSON.parse_string(FileAccess.get_file_as_string("res://recordings/squad/%s.json"%s))
  print(s,pilot.valid(batch))
 quit()
