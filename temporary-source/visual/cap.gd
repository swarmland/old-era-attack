extends SceneTree
func _initialize():
 for m in TriangleMesh.new().get_method_list():
  if "intersect" in m.name: print(m.name)
 quit()
