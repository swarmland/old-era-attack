extends SceneTree
const Match=preload("res://match.gd")
const Ranks=preload("res://march_layout.gd")
const Isles=preload("res://archipelago.gd")
func _initialize():
 var m=Match.new()
 for total in [3,8,16,40,90]:
  var repeats=0
  var invalid=0
  var near=INF
  var far=0.
  var bench=[]
  var max_shared=0
  var max_fail=null
  for s in Isles.SPANS:
   var p=Vector2(s[2],s[3])
   var q=Vector2(s[4],s[5])
   var end=p.lerp(q,.5)
   for i in 8:
    var axis=p.direction_to(q).rotated(i*TAU/8.)
    var group=[]
    for j in total:
     var start=end+axis*(-30.-2.*(j/6))+axis.orthogonal()*(j%6-2.5)*2.
     group.append({k="cavalry" if j%2==0 else "soldier",p=start,t=0,id=j})
    var t=Time.get_ticks_usec()
    var plan=Ranks.plan(m,group,end)
    bench.append(Time.get_ticks_usec()-t)
    var unique={}
    for at in plan.values():
     if not Isles.walkable(at): invalid+=1
     for other in unique: near=minf(near,at.distance_to(other))
     far=maxf(far,at.distance_to(end))
     unique[at]=true
    repeats+=total-unique.size()
    if total-unique.size()>max_shared:
     max_shared=total-unique.size()
     max_fail=[s,i]
  bench.sort()
  print("Units ",total," cases ",bench.size()," duplicates ",repeats," invalid ",invalid," nearest ",near," farthest ",far," worst ",max_shared," scenario ",max_fail," median us ",bench[28]," p95 ",bench[53])
 quit()
