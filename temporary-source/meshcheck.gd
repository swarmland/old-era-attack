extends SceneTree
func _initialize():
 var l=preload("res://landscape.gd")
 var mesh=l.land_mesh()
 print(mesh.get_faces().size()/3)
 quit()
