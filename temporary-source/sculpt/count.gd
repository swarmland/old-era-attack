extends SceneTree
func _initialize():play.call_deferred()
func play():
 var w=preload("res://world.gd").new()
 root.add_child(w)
 var total=0
 var corners=0
 for role in ["warrior","sun_knight","stonewarden","reaver","wizard","archon","geomancer","stormbinder","shooter","king"]:
  for variant in ([0,2,4] if role in ["shooter","king"] else [0]):
   var key=role+str(variant)
   for suffix in ["","8","1","-1","2","-2","5","-5","7","-7"]:
    var mesh=w.kit[key+suffix]
    total+=mesh.surface_get_array_len(0)
    corners+=mesh.surface_get_array_index_len(0)
 print("STATS ",total," ",corners)
 quit()
