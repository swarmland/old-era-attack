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
  distances(g,troops,-1)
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
   distances(g,troops,j)
   for i in 8:
    var b=troops[i]
    var rider=g.world.models[b.id]
    var q=Vector2(rider.position.x,rider.position.z)
    var foot=rider.footing
    var bare=q-foot
    var dir=Vector2(sin(rider.rotation.y),cos(rider.rotation.y))
    var offset=dir*.72
    var original=p.distance_to(Geometry2D.get_closest_point_to_segment(p,bare-offset,bare+offset))
    var moved=p.distance_to(Geometry2D.get_closest_point_to_segment(p,q-offset,q+offset))
    if last.has(i): stride=maxf(stride,last[i].distance_to(foot))
    last[i]=foot
    print("SPACE ",j," ",i," ",original," ",moved," ",foot.length()," ",q.distance_to(b.p))
  print("CHANGE ",stride)
 g.queue_free()
 await process_frame
 quit()

func distances(game,troops,index):
 for i in 8:
  var a=game.world.models[troops[i].id]
  var ax=a.basis.z
  if i%2==1: print("POSE ",index," ",i," ",a.position," ",a.rotation.y," ",troops[i].face," ",a.footing," ",a.pace)
  var tip=a.position+ax*.98
  var rump=a.position-ax*.87
  for j in range(i+1,16):
   var b=game.world.models[troops[j].id]
   var far=b.position
   var near=far
   if j<8:
    far+=b.basis.z*.98
    near-=b.basis.z*.87
   var points=Geometry3D.get_closest_points_between_segments(tip,rump,far,near)
   print("AXIS ",index," ",i," ",j," ",points[0].distance_to(points[1]))
