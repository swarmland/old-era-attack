extends SceneTree
func _initialize():
 for p in [Vector2(-23,-14),Vector2(-23,33),Vector2(-46,18)]:
  var m=preload("res://match.gd").new()
  m.humans[3]=true
  var site=m.Vale.closest(m,p)
  m.command(3,12,p)
  var r=m.rallies[0][3]
  var w=m.u[r.worker]
  for i in 600:
   m.tick(.05)
   m.effects.clear()
   if i%100==0: print(p,i," worker ",w.job," pos ", w.p," ai ",r.helper," guards ",m.Guardians.count(m,site))
  print("RESULT ",site.owner," ",site.id," ",w.job," ",w.p)
 quit()
