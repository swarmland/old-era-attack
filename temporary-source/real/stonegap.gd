extends SceneTree
var g
func _initialize(): play.call_deferred()
func snap(key): await process_frame
func play():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 print("READY")
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.graphics_notice=0
 var shots=[
  ["first",1,Vector2(33.,-2.),.086,-PI*.5,33.],
  ["hero",0,Vector2(33.,-2.),-.1,0.,33.],
  ["army",3,Vector2(33.,-2.),-.1,0.,26.]]
 for scene in [shots[1]]:
  if g.me>=0: g.reset()
  g.pick=scene[1]
  g.start("solo",false)
  g.address.hide()
  g.world.showcase(-1,0,0.,0)
  var p=scene[2]
  var key=scene[0]
  var m=g.sim
  m.u[g.me].p=p+Vector2(-7.,-.45) if key=="first" else p
  m.u[g.me].goal=m.u[g.me].p
  g.pitch=scene[3]
  g.yaw=scene[4]
  g.focus=p
  g.zoom=scene[5]
  g.hud.visible=false
  var troops=[]
  for i in 16:
   var side=i%2
   var point=p+Vector2((1. if side else -1.)*(1.2+2.*(i/8)),(i/2%4-2)*1.87)
   troops.append(m.spawn("cavalry" if i<8 else "soldier",side,point))
  m.crowns[0].summit={p=p+Vector2(1.,-4.),ends=30.}
  for j in 12:
   g.camera(.016)
   g.world.render(m,g.me,.016)
   m.effects.clear()
  await snap(key+"crest")
  m.crowns[0].summit.p=p+Vector2(-3.,1.5)
  for j in 12:
   g.camera(.016)
   g.world.render(m,g.me,.016)
  await snap(key+"bank")
  var goals=[]
  for troop in troops: goals.append(troop.p+Vector2(2.5,-5.))
  var last={}
  var stride=0.
  for j in 18:
   for i in troops.size(): m.walk(troops[i],goals[i],.04,3.3 if troops[i].k=="cavalry" else 2.1)
   m.clock+=.04
   g.camera(.04)
   g.world.render(m,g.me,.04)
   for i in 8:
    var b=troops[i]
    var rider=g.world.models[b.id]
    var q=Vector2(rider.position.x,rider.position.z)
    var foot=rider.footing
    var bare=q-foot
    var dir=Vector2(sin(rider.rotation.y),cos(rider.rotation.y))
    var offset=dir*.72
    for rock in m.u.values():
     if rock.k not in ["mountain","gold","tree"] or rock.p.distance_squared_to(q)>16.: continue
     var nose=Geometry2D.get_closest_point_to_segment(rock.p,q-offset,q+dir*1.19)
     print("ROCK ",j," ",i," ",rock.k," ",rock.p.distance_to(nose)-rock.r," ",rock.p," ",rock.r," ",q," ",dir)
    var original=p.distance_to(Geometry2D.get_closest_point_to_segment(p,bare-offset,bare+offset))
    var moved=p.distance_to(Geometry2D.get_closest_point_to_segment(p,q-offset,q+offset))
    if last.has(i): stride=maxf(stride,last[i].distance_to(foot))
    last[i]=foot
    print("SPACE ",j," ",i," ",original," ",moved," ",foot.length()," ",q.distance_to(b.p))
    for other in range(i+1,16):
     var neighbor=g.world.models[troops[other].id]
     var there=Vector2(neighbor.position.x,neighbor.position.z)
     var facing=Vector2(sin(neighbor.rotation.y),cos(neighbor.rotation.y))
     var near=there-facing*.72 if other<8 else there
     var far=there+facing*.98 if other<8 else there
     var closest=Geometry2D.get_closest_points_between_segments(q-offset,q+dir*.98,near,far)
     var distance=closest[0].distance_to(closest[1])
     print("AXIS ",j," ",i," ",other," ",distance)
    if j==17: print("END ",i," ",q-p," ",dir," ",foot," ",b.p-p)
  print("CHANGE ",stride)
 g.queue_free()
 await process_frame
 quit()
