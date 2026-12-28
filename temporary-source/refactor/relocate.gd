extends SceneTree

# Scratch refactor tool. Moves root-level code into its new directory and
# rewrites every res:// reference to it across the project's text files.
# Usage: Godot --headless --path . --script .tmp/refactor/relocate.gd -- <plan.txt> [apply]
# plan.txt: one "<file> <directory>" pair per line.

const TEXT=["gd","gdshader","gdshaderinc","tscn","tres","godot","cfg","py","md","command","yml","txt","toml"]
const SKIP=[".git",".godot",".tmp","recordings","__pycache__",".ruff_cache",".venv"]

func _init():
	var args=OS.get_cmdline_user_args()
	var root=ProjectSettings.globalize_path("res://")
	var plan={}
	var roots=DirAccess.get_files_at(root)
	for line in FileAccess.get_file_as_string(args[0]).split("\n"):
		var parts=line.strip_edges().split(" ",false)
		if parts.size()!=2: continue
		if not "*" in parts[0]:
			plan[parts[0]]=parts[1]
			continue
		for file in roots:
			if file.match(parts[0]) and not plan.has(file): plan[file]=parts[1]
	var apply=args.size()>1 and args[1]=="apply"
	for file in roots:
		if file.get_extension() in ["gd","gdshader","gdshaderinc"] and not plan.has(file): print("UNPLANNED ",file)
	var missing=[]
	for name in plan:
		if not FileAccess.file_exists(root+name): missing.append(name)
	if missing:
		print("MISSING ",missing)
		quit(1)
		return
	var pattern=RegEx.new()
	pattern.compile("res://([A-Za-z0-9_]+\\.(?:gdshaderinc|gdshader|gd|tscn))(?![A-Za-z0-9_])")
	# Runnable commands ("--script x.gd") and Markdown links ("](x.gd)").
	var command=RegEx.new()
	command.compile("(?<=script |\\]\\()([a-z_0-9]+\\.(?:gdshaderinc|gdshader|gd))(?![A-Za-z0-9_/])")
	var files=[]
	walk(root,"",files)
	var total=0
	for rel in files:
		var text=FileAccess.get_file_as_string(root+rel)
		var count=0
		for regex in [pattern,command]:
			var out=""
			var last=0
			for m in regex.search_all(text):
				var name=m.get_string(1)
				if not plan.has(name): continue
				var prefix="res://" if regex==pattern else ""
				out+=text.substr(last,m.get_start()-last)+prefix+plan[name]+"/"+name
				last=m.get_end()
				count+=1
			text=out+text.substr(last)
		if count==0: continue
		var out=text
		total+=count
		print("%4d %s"%[count,rel])
		if apply:
			var sink=FileAccess.open(root+rel,FileAccess.WRITE)
			sink.store_string(out)
			sink.close()
	print("references: ",total)
	if apply:
		for name in plan:
			DirAccess.make_dir_recursive_absolute(root+plan[name])
			var err=DirAccess.rename_absolute(root+name,root+plan[name]+"/"+name)
			if err!=OK:
				print("RENAME FAILED ",name," ",err)
				quit(1)
				return
		print("moved: ",plan.size())
	quit(0)

func walk(root,rel,files):
	var dir=DirAccess.open(root+rel)
	dir.include_hidden=true
	for sub in dir.get_directories():
		if sub in SKIP: continue
		walk(root,rel+sub+"/",files)
	for file in dir.get_files():
		if file.get_extension() in TEXT or file=="Makefile": files.append(rel+file)
