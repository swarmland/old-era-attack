extends SceneTree
func _initialize():
 for m in SurfaceTool.new().get_method_list():
  if "vertex" in m.name: print(m.name)
 quit()
