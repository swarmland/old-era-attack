extends SceneTree
const R=preload("res://playtest/reader.gd")
func _initialize():
 var m=preload("res://match.gd").new()
 var file=FileAccess.open("res://recordings/squad/game.bin",FileAccess.READ)
 var i=0
 while file.get_position()<file.get_length()-4:
  if i%600 or i<22800:
   var n=file.get_32()
   file.seek(file.get_position()+n)
  else:
   if not R.install(m,0,i,file.get_var()):
    print("bad ",i)
    break
   var groups={}
   var tip=null
   for b in m.u.values():
    if b.k!="siege" or b.t!=0 or b.hp<=0: continue
    var key=roundi(b.p.x/100.)*100
    groups[key]=groups.get(key,0)+1
    if not tip or b.p.x>tip.p.x: tip=b
   print(i/10," ",groups," ",[tip.id,tip.p,tip.wait] if tip else []," keep ",m.u[m.crowns[1].fort.keep].hp," gold ",m.u[0].gold," ",m.u[1].gold," ",m.u[2].gold)
  i+=1
 quit()
