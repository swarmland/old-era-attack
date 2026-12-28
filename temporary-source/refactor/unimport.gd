extends SceneTree

# Scratch tool. Move .import, .translation and .uid files created by the
# verification import (newer than the marker file) into .tmp/import-artifacts.
# Usage: Godot --headless --path . --script .tmp/refactor/unimport.gd -- <marker> [apply]

const SKIP=[".git",".godot",".tmp"]
const KINDS=["import","translation","uid"]

func _init():
	var args=OS.get_cmdline_user_args()
	var root=ProjectSettings.globalize_path("res://")
	var since=FileAccess.get_modified_time(root+args[0])
	var apply=args.size()>1 and args[1]=="apply"
	var found=[]
	walk(root,"",found,since)
	var counts={}
	for rel in found:
		counts[rel.get_extension()]=counts.get(rel.get_extension(),0)+1
		if apply:
			var target=root+".tmp/import-artifacts/"+rel
			DirAccess.make_dir_recursive_absolute(target.get_base_dir())
			if DirAccess.rename_absolute(root+rel,target)!=OK: print("FAILED ",rel)
	print(counts," apply=",apply)
	quit(0)

func walk(root,rel,found,since):
	var dir=DirAccess.open(root+rel)
	dir.include_hidden=true
	for sub in dir.get_directories():
		if not sub in SKIP: walk(root,rel+sub+"/",found,since)
	for file in dir.get_files():
		if file.get_extension() in KINDS and FileAccess.get_modified_time(root+rel+file)>=since:
			found.append(rel+file)
