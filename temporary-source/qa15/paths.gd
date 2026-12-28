extends SceneTree
const Match=preload("res://match.gd")
const A=preload("res://archipelago.gd")
func _initialize(): run.call_deferred()
func run():
 var m=Match.new()
 var total=0
 var fails=0
 var skipped=0
 var searches=0
 var trips={}
 m.indexing=true
 for b in m.u.values():
  if m.solid(b): m.index_unit(b)
 for t in 2:
  var origin=m.Fort.point(t,m.Fort.MUSTER)
  var worker=m.spawn("villager",t,origin)
  for b in m.u.values():
   if not b.k in m.SITES or b.hp<=0: continue
   var region=A.region(b.p)
   if region==A.HAVEN and not A.SPANS.any(func(s): return region in [s[0],s[1]]):
    skipped+=1
    continue
   total+=1
   var region_name=A.NAMES[region]
   trips[region_name]=trips.get(region_name,0)+1
   worker.job=b.id
   worker.p=origin
   m.navigation.routes.clear()
   var best=INF
   var mark=0
   var q=m.navigation.searches
   for step in 11000:
    if worker.p.distance_to(b.p)<m.Vale.GATHER_RANGE: break
    m.clock+=.05
    m.navigation.begin_turn()
    var rate=4.*m.Vale.speed(worker.p)
    m.walk(worker,b.p,.05,rate)
    if worker.p.distance_to(b.p)<best-1.:
     mark=step
     best=worker.p.distance_to(b.p)
    if step-mark>2600: break
   searches+=m.navigation.searches-q
   if worker.p.distance_to(b.p)>=m.Vale.GATHER_RANGE:
    fails+=1
    print("STUCK t",t," ",region_name," ",b.id," ",b.k," ",b.p," last ",worker.p," gap ",snapped(worker.p.distance_to(b.p),.1)," searches ",m.navigation.searches-q)
   if total%50==0: print("PROGRESS ",total," failures ",fails)
 print("SUMMARY ",total," fails ",fails," searches ",searches," skipped ",skipped," ",trips)
 quit(int(fails>0))
