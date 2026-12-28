extends SceneTree
func _initialize():
 var m=preload("res://match.gd").new()
 var a=m.u[13]
 var site=m.Vale.closest(m,Vector2(-21,18))
 a.job=site.id
 a.manual=true
 for i in 700:
  m.Vale.work(m,a,.05,4.*m.Vale.speed(a.p))
  if i%100==0: print(a.p)
 for b in m.u.values():
  if b.p.distance_to(a.p)<4: print(b.k,b.p,b.r)
 quit()
