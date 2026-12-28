extends SceneTree
func _init():
 var m=preload("res://match.gd").new()
 m.Bots.draft(m,0)
 for i in 8400:
  m.tick(.05)
  m.effects.clear()
  if i%600==599:
   for t in 2:
    var f=m.crowns[t].fort
    var sites=[]
    for b in m.u.values():
     if b.t==t and b.k=="villager" and m.u.has(b.job) and m.u[b.job].get("rich",false):
      var job=m.u[b.job]
      sites.append([job.k,job.p,roundi(job.p.distance_to(b.p))])
    print(int(m.clock)," ",t," study ",roundi(f.study)," held ",f.held," jobs ",sites)
 quit()
