extends SceneTree
const M=preload("res://match.gd")
func _initialize():
 var m=M.new()
 var totals=[0,0,0,0,0,0]
 for b in m.u.values():
  var i=m.Vale.Isles.region(b.p)
  if i<0: print("wet ",b.id," ",b.k," ",b.p)
  if b.k in m.SITES: totals[i]+=b.capacity
 print(totals," units ",m.u.size())
 for i in 120: m.tick(1./30.)
 print("ok ",m.navigation.searches)
 quit()
