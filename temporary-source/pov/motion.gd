extends SceneTree
const Reader=preload("res://.tmp/pov/reader.gd")
func _initialize():
 var m=preload("res://match.gd").new()
 var file=FileAccess.open("res://.tmp/pov/game.bin",FileAccess.READ)
 var f=0
 var tracks={}
 var out=FileAccess.open("res://.tmp/pov/idle.jsonl",FileAccess.WRITE)
 while file.get_position()<file.get_length()-4:
  if f%20:
   file.seek(file.get_position()+4+file.get_32())
  else:
   var p=file.get_var()
   if not p or not Reader.install(m,0,f,p): break
   if f==1200:
    var u=m.u[2]
    for goal in [Vector2(-436.5,91.5),Vector2(24,0),Vector2(-437,92.5)]:
     var q=u.p.move_toward(goal,.28)
     print("from ",u.p," goal ",goal," valid ",m.Vale.Isles.walkable(goal)," step ",q," legal ",m.Vale.Isles.walkable(q))
   for unit in m.u.values():
    if unit.t>1 or not unit.k in ["warrior","wizard","shooter","soldier","archer","villager","siege","cavalry"]:continue
    if not tracks.has(unit.id) or unit.p!=tracks[unit.id][0] or unit.hp<=0 or unit.wait>0:
     tracks[unit.id]=[unit.p,f]
    if f-tracks[unit.id][1]>=1200 and m.Vale.Isles.bridge(unit.p):
     out.store_line(JSON.stringify([unit.id,unit.k,unit.t,unit.p.x,unit.p.y,tracks[unit.id][1]/10,f/10,unit.job]))
  f+=1
 print("checked ",f)
 quit()
