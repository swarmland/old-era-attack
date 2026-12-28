extends SceneTree

# Scratch tool. Replace the copied failures counter and check() helper in
# tests/*.gd with the shared tests/suite.gd base. Only exact copies change.
# Usage: Godot --headless --path . --script .tmp/refactor/suites.gd -- [apply]

func _init():
	var apply="apply" in OS.get_cmdline_user_args()
	var root=ProjectSettings.globalize_path("res://tests/")
	var helper=RegEx.new()
	helper.compile("\\nvar failures=0\\n\\n?func check\\((\\w+),(\\w+)\\):\\n if \\1: print\\(\"PASS \",\\2\\)\\n else:\\n  failures\\+=1\\n  push_error\\(\\2\\)\\n")
	var changed=0
	for file in DirAccess.get_files_at(root):
		if not file.begins_with("test") or file.get_extension()!="gd": continue
		var text=FileAccess.get_file_as_string(root+file)
		if not text.begins_with("extends SceneTree\n"):
			print("skip (base) ",file)
			continue
		var found=helper.search_all(text)
		if found.size()!=1:
			print("skip (custom) ",file)
			continue
		var m=found[0]
		var rest=text.substr(m.get_end())
		text=text.substr(0,m.get_start())+"\n\n"+rest.trim_prefix("\n")
		text="extends \"res://tests/suite.gd\"\n"+text.substr("extends SceneTree\n".length())
		changed+=1
		print("shared ",file)
		if apply:
			var sink=FileAccess.open(root+file,FileAccess.WRITE)
			sink.store_string(text)
			sink.close()
	print("changed: ",changed)
	quit(0)
