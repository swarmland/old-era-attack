extends SceneTree
const Match=preload("res://match.gd")
const View=preload("res://team_view.gd")
const Scouting=preload("res://scouting.gd")
const Sight=preload("res://sight.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func check_sight():
 var sim=Match.new()
 var grid=Sight.new()
 var hero=sim.u[1]
 var pos=Vector2(-32.,-32.)
 hero.p=pos
 hero.scope=true
 grid.rebuild(sim,[hero],hero.t)
 check(grid.contains(pos+Vector2(54.99,0)) and not grid.contains(pos+Vector2(55.,0)),"Scoped radius is strict across negative cell boundaries")
 hero.scope=false
 grid.rebuild(sim,[hero],hero.t)
 check(not grid.contains(pos+Vector2(54.99,0)) and grid.contains(pos),"Scope changes invalidate previous answers")
 hero.hp=0
 grid.rebuild(sim,[hero],hero.t)
 check(not grid.contains(pos),"Dead observers contribute no cached sight")
 for i in 60:
  sim.spawn("scout" if i%3==0 else "archer",i%2,Vector2(i%10*16-77,i/10*18-48))
 for side in 2:
  grid.rebuild(sim,sim.u.values(),side)
  var parity=true
  for x in range(-112,113,4):
   for y in range(-64,65,4):
    var point=Vector2(x,y)
    if grid.contains(point)!=sim.seen(point,side): parity=false
  check(parity,"Indexed visibility matches live scans for team "+str(side))

func _initialize():
 check_sight()
 for t in 2:
  var m=Match.new()
  var view=View.new()
  var sight=Sight.new()
  var local=Scouting.new()
  var remote=Scouting.new()
  var p=Vector2(0,-34)
  var warrior=m.u[4*(1-t)]
  warrior.p=p
  var stable=m.spawn("stable",1-t,p)
  var engine=m.spawn("siege",1-t,p)
  m.spawn("academy",t,p+Vector2(60,0))
  m.spawn("armory",1-t,p+Vector2(0,75))
  sight.rebuild(m,m.u.values(),t)
  local.observe(m.u.values(),sight,t,0.)
  check(local.records.is_empty(),"No reports from hidden, friendly or neutral units")
  var scout=m.spawn("scout",t,p+Vector2(20,0))
  sight.rebuild(m,m.u.values(),t)
  local.observe(m.u.values(),sight,t,1.)
  var filtered=view.build(m,t,[])
  remote.observe(filtered.u.values(),view.sight,t,1.)
  check(local.records==remote.records and local.records.size()==3,"Same scouting from full and filtered views")
  check(local.hero_note("warrior",1.)=="North river  ·  <1s","Hero reported by coarse sector")
  check(not local.records.warrior.has("p") and not local.records.stable.has("hp"),"No coordinates or live stats stored")
  scout.hp=0
  warrior.p=Vector2(0,36)
  stable.hp=0
  engine.hp=0
  sight.rebuild(m,m.u.values(),t)
  local.observe(m.u.values(),sight,t,6.)
  filtered=view.build(m,t,[])
  remote.observe(filtered.u.values(),view.sight,t,6.)
  check(local.records==remote.records and local.hero_note("warrior",6.)=="North river  ·  5s","Unseen movement or destruction cannot update a report")
  check(local.age("siege",16.)=="" and local.hero_note("warrior",16.)=="","Mobile sightings expire at 15 seconds")
  check(local.age("stable",90.)=="89s" and local.age("stable",91.)=="","Buildings expire at 90 seconds")
  local.observe([],sight,1-t,7.)
  check(local.records.is_empty(),"Team switch clears observations")
  remote.observe([],sight,t,0.)
  check(remote.records.is_empty(),"Clock rewind clears observations")
  local.reset()
  check(local.team==-1,"Session reset clears team")
 quit(failures)
