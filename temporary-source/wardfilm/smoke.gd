extends SceneTree
func _initialize():
 var g=load("res://main.tscn").instantiate()
 root.add_child.call_deferred(g)
