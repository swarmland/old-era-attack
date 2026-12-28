extends SceneTree

# Scratch tool. Move lines [start,end] (1-based, inclusive) from one project
# file to the end of another, byte for byte.
# Usage: Godot --headless --path . --script .tmp/refactor/splice.gd -- <src> <start> <end> <dst>

func _init():
	var args=OS.get_cmdline_user_args()
	var root=ProjectSettings.globalize_path("res://")
	var src=root+args[0]
	var first=int(args[1])
	var last=int(args[2])
	var dst=root+args[3]
	var lines=FileAccess.get_file_as_string(src).split("\n")
	if first<1 or last<first or last>lines.size():
		print("bad range")
		quit(1)
		return
	var moved=lines.slice(first-1,last)
	var kept=lines.slice(0,first-1)+lines.slice(last)
	var existing=FileAccess.get_file_as_string(dst) if FileAccess.file_exists(dst) else ""
	if existing!="" and not existing.ends_with("\n"): existing+="\n"
	var sink=FileAccess.open(dst,FileAccess.WRITE)
	sink.store_string(existing+"\n".join(moved)+"\n")
	sink.close()
	sink=FileAccess.open(src,FileAccess.WRITE)
	sink.store_string("\n".join(kept))
	sink.close()
	print("moved %d lines: %s -> %s"%[moved.size(),moved[0].left(60),moved[-1].left(60)])
	quit(0)
