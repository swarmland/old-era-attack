extends SceneTree
func _initialize():
 for p in [Vector2(-23,-14)]:
  var m=preload("res://match.gd").new()
  m.humans[3]=true
  var site=m.Vale.closest(m,p)
  m.command(3,12,site.p)
  var raid=m.rallies[0][3]
  var worker=m.u[raid.worker]
  var helper=m.u[raid.helper]
  print("START ",p," ",raid)
  for i in 5600:
   m.tick(.05)
   m.effects.clear()
   if i%400==0: print(m.clock," hero ",helper.p," hp ",helper.hp," worker ",worker.p," HP ",worker.hp," job ",worker.job," camp ",site.id," own ",site.owner," guarded ",m.Vale.guarded(m,site))
   if site.owner==0:
    print("CAPTURE ",m.clock)
    break
 quit()
