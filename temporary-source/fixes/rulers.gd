extends SceneTree
func _init():
 var m=preload("res://match.gd").new()
 for j in 3600:
  m.tick(.05)
  m.effects.clear()
  if j%600==599:
   for t in 2:
    var c={}
    for b in m.u.values():
     if b.t==t and b.hp>0:
      c[b.k]=c.get(b.k,0)+1
      if b.k=="foundation":print("  ",b.blueprint," ",b.progress)
    print(roundi(m.clock)," ",t," ",m.banks[t]," ",m.crowns[t].town.food," ",c)
 quit()
