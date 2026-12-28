extends SceneTree
func _initialize():
 for item in ClassDB.class_get_method_list("Logger"):
  if item.name=="_log_error": print(item)
 quit()
