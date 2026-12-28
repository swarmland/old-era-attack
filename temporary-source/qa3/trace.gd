extends SceneTree
const M=preload("res://match.gd")
func _initialize():
 var m=M.new()
 var a=m.spawn("villager",0,Vector2(-22.61229,30.987))
 m.indexing=true
 for b in m.u.values():
  if b.id!=a.id: m.index_unit(b)
  if b.p.distance_to(Vector2(-22,20))<6: print(b.id," ",b.k," ",b.p," radius ",b.r)
 var goal=Vector2(-23,-14)
 for i in 200:
  m.clock+=.05
  m.navigation.begin_turn()
  m.walk(a,goal,.05,4.)
  var route=m.navigation.routes.get(a.id,{})
  if i>42 and i%5==0: print(i," ",a.p," hit ",m.contact.id if m.contact else -1," ",route.get("next")," ",route.get("points"))
 quit()
