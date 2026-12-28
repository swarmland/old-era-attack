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

func _initialize():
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
