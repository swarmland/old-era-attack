extends SceneTree
var g
func _initialize(): play.call_deferred()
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
 for scene in shots:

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
  var positions=troops.map(func(t):return t.p)
  var ranges=troops.map(func(t):return m.u[g.me].p.distance_to(t.p)-t.r)
  for j in 12:
   g.camera(.016)
   g.world.render(m,g.me,.016)
   m.effects.clear()

  print("FIXED ",key," ",positions==troops.map(func(t):return t.p)," ",ranges==troops.map(func(t):return m.u[g.me].p.distance_to(t.p)-t.r))
  for i in [4,5]:
   var t=troops[i]
   var a=g.world.models[t.id]
   var centre=Vector2(a.position.x,a.position.z)
   print("SPACE ",key," ",i," delta ",centre.distance_to(t.p)," centre ",centre.distance_to(p)," active ",a.visible)
   if key=="army" and i==4:
    for loc in [t.p,centre]:
     var e=InputEventMouseButton.new()
     e.position=g.world.cam.unproject_position(g.world.pos(loc,.86))
     g.squad_ui.pick(g,e)
     print("PICK ",loc," ",g.squad_ui.ids.has(t.id))
 g.queue_free()
 await process_frame
 quit()
