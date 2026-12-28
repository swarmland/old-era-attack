extends SceneTree
func _initialize():
 for m in ClassDB.class_get_method_list("TriangleMesh",true): print(m.name)
 quit()
