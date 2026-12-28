extends SceneTree
func _initialize():
 var formation=preload("res://formation.gd").new()
 var eye=preload("res://sight.gd").new()
 var crowns=[{summit={p=Vector2.ZERO}},{summit={p=Vector2(-40.,10.)}}]
 for size in [16,64,128,256]:
  var units=[]
  for i in size:
   var pos=crowns[i%2].summit.p+Vector2.from_angle(i*2.39996)*sqrt((i+.5)/size)*10.
   units.append({id=i,k="cavalry" if i%4<2 else "soldier",t=0,hp=1.,p=pos})
  for i in 1024:
   units.append({id=i+size,k="tree",t=2,hp=1.,p=Vector2(-90.,0.)})
  var times=[]
  for frame in 105:
   var start=Time.get_ticks_usec()
   formation.index_saddles(units,0,eye,crowns)
   for i in size:
    formation.file_room(units[i].p,Vector2.RIGHT,units[i].k=="cavalry",[Vector2.ZERO])
   if frame>=5: times.append(Time.get_ticks_usec()-start)
  times.sort()
  print("RANK ",size," + 1024 trees, us median ",times[50]," p95 ",times[94])
 quit()
