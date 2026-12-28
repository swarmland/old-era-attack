extends SceneTree
const Match=preload("res://match.gd")
const Reader=preload("res://.tmp/pov/reader.gd")
const D="res://.tmp/pov/"
func _initialize():
 var m=Match.new()
 var file=FileAccess.open(D+"game.bin",FileAccess.READ)
 var f=0
 var total=file.get_length()
 var output=FileAccess.open(D+"audit.jsonl",FileAccess.WRITE)
 while file.get_position()<total-4:
  if f%20:
   var length=file.get_32()
   file.seek(file.get_position()+length)
  else:
   var packet=file.get_var()
   if not packet: break
   if not Reader.install(m,0,f,packet):
    print("FAILED ",f," base ",packet[0]," clock ",m.clock)
    f+=1
    continue
   m.reset_index()
   m.indexing=true
   for b in m.u.values(): m.index_unit(b)
   var data={s=f/10,teams=[],water=[],edge=[],clump=[],overlap=[]}
   for t in 2:
    var city=m.crowns[t]
    var work={units={},idle=city.town.idle,boats=city.fort.get("naval",false),royals=[],targets=[],stuck=[]}
    var siege_point=m.Fort.point(1-t,m.Fort.KEEP)
    for unit in m.u.values():
     if unit.hp<=0 or unit.t!=t: continue
     if not m.Vale.Isles.walkable(unit.p): data.water.append([unit.id,unit.k,unit.p.x,unit.p.y])
     if unit.job==-2 and unit.k=="siege":
      work.royals.append([unit.id,roundi(unit.hp),unit.p.x,unit.p.y,roundi(unit.p.distance_to(siege_point))])
     work.units[unit.k]=work.units.get(unit.k,0)+1
     if unit.id>=8 or unit.k=="king": continue
     var plan=m.plan_turn(unit,true,false)
     var b=m.select_target(unit,m.troop_stats(unit),plan,true,false)
     work.targets.append([unit.id,roundi(plan.destination.x),roundi(plan.destination.y),b.id if b else -1,b.k if b else "",roundi(b.hp) if b else -1])
     for other in m.u.values():
      if other.id==unit.id or other.hp<=0: continue
      var gap=unit.p.distance_to(other.p)
      if gap<unit.r+other.r-.19 and m.solid(other): data.overlap.append([unit.id,other.k,other.id,gap])
      if unit.k=="shooter" and other.t==t and gap<2.5 and gap>.95 and Vector2(sin(unit.face),cos(unit.face)).dot(unit.p.direction_to(other.p))>.94:
       data.clump.append([unit.id,other.k,other.id,gap])
     if unit.id==2 and f in [1200,2400,9000,18000,24000]:
      var origin=unit.p
      var local=[]
      for b2 in m.u.values():
       if b2.id!=unit.id and b2.hp>0 and b2.p.distance_to(unit.p)<7: local.append([b2.id,b2.k,b2.p,b2.r])
      print("TIDE ",f/10," ",unit.p," goal ",plan.destination," on deck ",m.Vale.Isles.bridge(unit.p)," near ",local.slice(0,6))
      m.navigation.plan(m,unit,plan.destination)
      print("PATH ",m.navigation.routes[unit.id].points.slice(0,4))
      for j in 100:
       m.navigation.begin_turn()
       m.walk(unit,plan.destination,.05,5.6)
       m.clock+=.05
      print("WALK ",unit.p.distance_to(origin))
      unit.p=origin
      m.clock=f*.1
    data.teams.append(work)
   output.store_line(JSON.stringify(data))
  f+=1
 print("DONE ",f)
 quit()
