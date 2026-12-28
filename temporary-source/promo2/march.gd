extends SceneTree
const DT=1./30.
func _initialize(): run.call_deferred()
func run():
 RenderingServer.render_loop_enabled=false
 seed(733)
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.set_graphics(3)
 g.sound.score.level=0
 g.pick=3
 g.start("solo",false)
 Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
 g.graphics_notice=0.
 g.address.visible=false
 var m=g.sim
 var w=g.world
 var cam=w.cam
 var p=Vector2(-315,210.4)
 var dir=Vector2(60,-33).normalized()
 var squad=PackedInt32Array()
 for row in 5:
  for col in 4:
   var b=m.spawn(["cavalry","cavalry","soldier","archer","archer"][row],0,p-dir*row*1.65+dir.orthogonal()*(col-1.5)*1.46)
   b.goal=b.p
   b.face=atan2(dir.x,dir.y)
   squad.append(b.id)
 for f in 300:
  var t=f/30.
  if f==9: g.squad_ui.select(g,squad,false)
  if f==21: g._unit_command(m.RTS.MOVE,p+dir*42.)
  if f%3!=0: m.tick(.05)
  g.acc=-1.
  g.focus=p+dir*(3.6*t-1.)
  g.zoom=26.-5.*smoothstep(0.,5.,t)
  g.hud.visible=f<150
  g._process(DT)
  if f>=150:
   var lead=w.pos(m.u[squad[1]].p)
   var forward=Vector3(dir.x,0,dir.y)
   var right=Vector3(-dir.y,0,dir.x)
   cam.projection=Camera3D.PROJECTION_PERSPECTIVE
   cam.fov=50.
   cam.position=lead+forward*7.+right*(3.+(t-5.)*.7)+Vector3.UP*(2.6+(t-5.)*.65)
   cam.look_at(lead-forward*2.+Vector3.UP*1.)
  RenderingServer.force_draw(true,DT)
  await process_frame
 g.queue_free()
 await process_frame
 quit()
