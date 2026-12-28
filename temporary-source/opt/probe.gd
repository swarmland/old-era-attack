extends SceneTree
func _initialize():
 var world=preload("res://world.gd").new()
 print("Cache dir ",OS.get_user_data_dir()," write ", FileAccess.open("user://old-era-mesh-probe.tmp",FileAccess.WRITE)!=null)
 if FileAccess.file_exists("user://old-era-mesh-probe.tmp"): DirAccess.remove_absolute("user://old-era-mesh-probe.tmp")
 world.free()
 quit()
