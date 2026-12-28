extends SceneTree
const Match=preload("res://match.gd")
func _initialize():
 for trial in 8:
  var t=trial%2
  var speed=[4.,5.5,3.,4.5,6.,7.5,8.,10.][trial]
  var m=Match.new()
  var a=m.spawn("villager",t,m.Fort.point(t,67.))
  var start=a.p
  m.indexing=true
  for b in m.u.values():
   if b.id!=a.id: m.index_unit(b)
  var total=0
  var failed=0
  for origin in m.u.values():
   if origin.k not in m.SITES or not origin.rich: continue
   start=origin.p+Vector2.from_angle(float(origin.id))*(origin.r+a.r+.2)
   if m.overlaps_solid(a,start) or not m.Vale.Isles.walkable(start): start=origin.p+Vector2.DOWN*(origin.r+a.r+.2)
   print("Testing ",t," ",origin.id," failures ",failed," of ",total)
   for b in m.u.values():
    if b.k not in m.SITES or not b.rich or origin.id==b.id: continue
    a.p=start
    m.navigation.routes.clear()
    var ref=a.p
    var last=0
    var searches=m.navigation.searches
    for i in 13000:
     m.clock+=.05
     m.navigation.begin_turn()
     m.walk(a,b.p,.05,speed)
     if a.p.distance_to(b.p)<m.Vale.GATHER_RANGE: break
     if a.p.distance_to(ref)>3.:
      ref=a.p
      last=i
     if i-last>400: break
    total+=1
    if a.p.distance_to(b.p)>=m.Vale.GATHER_RANGE:
     failed+=1
     print("FAIL ",speed," ",t," from ",origin.id," ",start," to "," ",b.id," ",b.k," ",b.p," reached ",a.p," gap ",a.p.distance_to(b.p)," searches ",m.navigation.searches-searches)
  print("Speed ",speed," team ",t," failed ",failed," of ",total)
  m.reset_index()
 quit()
