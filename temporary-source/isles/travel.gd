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
 for j in 18:
  for i in 100: 
   m.tick(.05)
   m.effects.clear()
  print(int(m.clock)," ",m.u[0].p," ",m.u[4].p," ",m.navigation.searches," ",m.crowns[0].fort.supply," ",m.crowns[1].fort.supply)
 quit()
