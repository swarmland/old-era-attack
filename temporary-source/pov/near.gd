extends SceneTree
const Reader=preload("res://.tmp/pov/reader.gd")
func _initialize():
 var m=preload("res://match.gd").new()
 var file=FileAccess.open("res://.tmp/pov/game.bin",FileAccess.READ)
 for f in 30481:
  if f not in [28660,29980,30000,30020,30060,30100]:
   var n=file.get_32()
   file.seek(file.get_position()+n)
   continue
  if not Reader.install(m,0,f,file.get_var()):break
  var a=m.u[5 if f==28660 else 1]
  print(f," player ",a.p)
  for b in m.u.values():
   if a.id!=b.id and b.hp>0 and b.p.distance_to(a.p)<3.0:
    print(b.k," ",b.t," ",b.id," ",b.p," dist ",a.p.distance_to(b.p)," radii ",a.r+b.r)
 quit()
