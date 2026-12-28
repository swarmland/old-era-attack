extends SceneTree

# Scratch check. Compile every script and shader in the code directories and
# load the main scene, without running any of them.
const DIRS=["game","sim","net","render","render/shaders","hud","audio","tools","tests","playtest"]

func _init():
	var bad=0
	var count=0
	for dir in DIRS:
		for file in DirAccess.get_files_at("res://"+dir):
			var path="res://"+dir+"/"+file
			if file.get_extension()=="gd":
				var script=load(path)
				count+=1
				if script==null or not script.can_instantiate():
					print("BROKEN ",path)
					bad+=1
			elif file.get_extension()=="gdshader":
				var shader=load(path)
				count+=1
				if shader==null or shader.get_code().is_empty():
					print("BROKEN ",path)
					bad+=1
	var scene=load("res://main.tscn")
	if scene==null or scene.instantiate().get_script().resource_path!="res://game/game.gd":
		print("BROKEN main.tscn")
		bad+=1
	print("loaded %d resources, %d broken"%[count,bad])
	quit(bad)
