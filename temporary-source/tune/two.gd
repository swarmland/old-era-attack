extends SceneTree
func _init():
 var m=preload("res://match.gd").new()
 for t in 2:
  var site
  for b in m.u.values():
   if b.k=="water" and b.rich and m.Vale.Isles.region(b.p)==3+t: site=b
  for b in m.u.values():
   if b.k=="villager" and b.t==t:
    b.job=site.id
    for step in 2400:
     m.clock+=.05
     m.navigation.begin_turn()
     m.walk(b,site.p,.05,m.STATS.villager[1]*m.Vale.speed(b.p))
     if site.p.distance_to(b.p)<m.Vale.GATHER_RANGE:
      print(t," ",b.home," ",site.p," ",step*.05)
      break
    print("END ",b.p," ",m.navigation.searches)
 quit()
