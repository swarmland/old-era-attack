extends SceneTree
const DT=1./30.
var g
func _initialize(): run.call_deferred()
func run():
 RenderingServer.render_loop_enabled=false
 seed(153)
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.set_graphics(3)
 g.sound.score.level=0
 for scene in 6:
  if g.me>=0: g.reset()
  g.pick=[3,3,0,2,1,1][scene]
  g.choose_lineage([0,0,0,3,0,0][scene])
  g.start("solo",false)
  g.graphics_notice=0.
  g.address.visible=false
  Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
  var m=g.sim
  var w=g.world
  var cam=w.cam
  var a=m.u[g.me]
  var p=[Vector2(-410,240),Vector2(-408,240),Vector2(-8,1),Vector2(-9,1),Vector2(-317,211.5),Vector2(-3,-5)][scene]
  a.p=p
  a.goal=p
  g.focus=p
  g.hud.visible=scene in [1,2,3,4]
  g.hero_zoom=12.
  g.hero_distance=12.
  if scene in [2,3]:
   for j in 10:
    var b=m.spawn("soldier" if j%3 else "cavalry",1,p+Vector2(2.5+j%3*1.35,-4.5+j*.85))
    b.goal=p
    b.target=a.id
   for j in 5:
    var b=m.spawn("soldier",0,p+Vector2(-3,-3+j*1.45))
    b.goal=p+Vector2(4,0)
  for f in 126:
   var t=f/125.
   if scene==1:
    g.zoom=40.-14.*t
    g.focus=p+Vector2(6.-9.*t,0)
   if scene==2:
    if f==8: m.command(a.id,1,p)
    if f==32: m.command(a.id,3,p)
   if scene==3:
    if f==9: m.command(a.id,3,p+Vector2(3,0))
    if f==48: m.command(a.id,1,p+Vector2(2,0))
   if scene==4:
    g.yaw=-1.068
    g.pitch=-.12+.11*t
   if f%3!=0:
    if scene==4: g.apply_controls(g.me,Vector2.UP,-Basis.from_euler(Vector3(g.pitch,g.yaw,0)).z,false)
    m.tick(.05)
   g.acc=-1.
   g._process(DT)
   if scene in [0,5]:
    w.view_model.visible=false
    cam.projection=Camera3D.PROJECTION_PERSPECTIVE
    cam.fov=48.
    if scene==0:
     cam.position=Vector3(-390.-8.*t,15.-5.*t,254.-8.*t)
     cam.look_at(Vector3(-413,3.5,239))
    else:
     cam.position=Vector3(-14.+10.*t,7.+3.*t,9.-4.*t)
     cam.look_at(Vector3(1,2,-15))
   RenderingServer.force_draw(true,DT)
   await process_frame
  print("scene done ",scene)
 g.queue_free()
 await process_frame
 quit()
