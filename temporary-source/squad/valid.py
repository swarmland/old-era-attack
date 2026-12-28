from pathlib import Path
s=Path('playtest/controller.gd').read_text()
lines=s.splitlines(True)
for i in range(len(lines)):
 l=lines[i]
 if l.endswith(': return false\n'):
  lines[i]=l.replace('return false',f'return reject({i+1})')
Path('.tmp/squad/debug.gd').write_text(''.join(lines)+'\nfunc reject(i):\n print("invalid line ",i)\n return false\n')
Path('.tmp/squad/validate.gd').write_text('''extends SceneTree
func _initialize():
 var pilot=preload("res://.tmp/squad/debug.gd").new()
 for s in [0,240,1100,2160,2390,2700]:
  var batch=JSON.parse_string(FileAccess.get_file_as_string("res://recordings/squad/%s.json"%s))
  print(s,pilot.valid(batch))
 quit()
''')
