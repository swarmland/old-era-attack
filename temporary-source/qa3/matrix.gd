extends SceneTree
const Match=preload("res://match.gd")
func _initialize():
 for t in 2:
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
    var best=INF
    var last=0
    var searches=m.navigation.searches
    for i in 11000:
     m.clock+=.05
     m.navigation.begin_turn()
     m.walk(a,b.p,.05,4. if t==0 else 5.5)
     if a.p.distance_to(b.p)<m.Vale.GATHER_RANGE: break
     if a.p.distance_to(b.p)<best-.1:
      best=a.p.distance_to(b.p)
      last=i
     if i-last>2800: break
    total+=1
    if a.p.distance_to(b.p)>=m.Vale.GATHER_RANGE:
     failed+=1
     print("FAIL ",t," from ",origin.id," ",start," to "," ",b.id," ",b.k," ",b.p," reached ",a.p," gap ",a.p.distance_to(b.p)," searches ",m.navigation.searches-searches)
  print("Team ",t," failed ",failed," of ",total)
  m.reset_index()
 quit()
