extends SceneTree
func _initialize():
 print(AudioServer.has_method("lock"),AudioServer.has_method("unlock"))
 quit()
