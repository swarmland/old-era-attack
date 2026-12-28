extends SceneTree
func _init():
 var m=preload("res://match.gd").new()
 var workers=[m.u[10],m.u[13]]
 for site in m.u.values():
  if site.k not in m.SITES or site.p.x>0: continue
  var result=[]
  for worker in workers:
   worker.p=worker.home
   worker.job=site.id
   worker.manual=true
   worker.wait=999
   for j in 400:
    m.Vale.work(m,worker,.05,4*m.Vale.speed(worker.p))
    if worker.p.distance_to(site.p)<3.5: break
   result.append(snappedf(worker.p.distance_to(site.p),.1))
  if result.max()>3.5: print("BLOCK ",site.k," ",site.p," ",result)
 print("Trail center ",m.Vale.trail_z(0.)," outer ",m.Vale.trail_z(35.))
 quit()
