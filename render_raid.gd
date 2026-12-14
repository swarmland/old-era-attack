extends SceneTree

# Normal-speed performance reel. First two camera moves are staged.
# The final twelve seconds use the solo match, controls and raid logic.
const DT=1./30.
var g
var m
var a

func _initialize(): run.call_deferred()

func place(b,p):
 b.p=p
 b.goal=p
 b.target=-1

func setup():
 if g.me>=0: g.reset()
 g.pick=1
 g.choose_lineage(0)
 g.start("solo",false)
 Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
 m=g.sim
 a=m.u[g.me]
 m.clock=m.Dragon.WAKE
 m.Dragon.update(m)
 place(a,Vector2(1.,-30.))
 place(m.u[0],Vector2(-5.,-34.))
 place(m.u[2],Vector2(6.,-32.))
 g.yaw=.065
 g.pitch=.061

func play(f):
 var move=Vector2.ZERO
 var fire=false
 var boss=m.u[m.raid.id]
 var delta=boss.p-a.p
 g.yaw=lerp_angle(g.yaw,atan2(-delta.x,-delta.y),.19)
 g.pitch=lerpf(g.pitch,atan2(1.25,delta.length()),.16)
 if f<33: move=Vector2.UP
 if f>92 and f<122: move=Vector2.RIGHT
 if f>168 and f<212: move=Vector2.LEFT
 fire=f>26
 if f==73: g.issue(g.Cmd.EQUIP+1,boss.p)
 if f==151: g.issue(g.Cmd.EQUIP,boss.p)
 if f==216: g.issue(g.Cmd.RELOAD,boss.p)
 if f==175: g.issue(g.Cmd.JUMP,boss.p)
 # Two 50 ms simulation ticks for every three 30 Hz film frames.
 if f%3!=0:
  g.apply_controls(g.me,move,-Basis.from_euler(Vector3(g.pitch,g.yaw,0)).z,fire)
  m.tick(.05)
 g.acc=-1.
 g._process(DT)

func view():
 var w=g.world
 var cam=w.cam
 var origin=w.pos(m.Dragon.DEN)
 g.hud.visible=false
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 w.showcase(-1,0,0.,1)
 m.effects.clear()
 var boss=m.u[m.raid.id]
 for j in 360:
  var t=j*DT
  var u=smoothstep(0.,6.3,t)
  m.clock=m.Dragon.WAKE+t
  m.raid.fight=t>=2.6
  boss.wait=clampf(5.12-t,0.,2.) if t>=3.12 else 0.
  if j<180:
   var angle=.87-u*.57
   var radius=lerpf(12.3,7.35,smoothstep(0.,4.8,t))
   cam.fov=lerpf(36.,44.,u)
   var focus=origin+Vector3(0,2.63+1.14*u,.59+1.63*u)
   cam.position=focus+Vector3(sin(angle)*radius,.21-.78*u,cos(angle)*radius)
   cam.look_at(focus)
  else:
   var v=(t-6.)/6.
   cam.fov=49.
   var focus=origin+Vector3(0,3.17,.04)
   var angle=-.936+.722*v
   cam.position=focus+Vector3(sin(angle)*14.87,-.69+2.14*v,cos(angle)*14.87)
   cam.look_at(focus)
   boss.wait=clampf(10.5-t,0.,2.) if t>=8.5 else 0.
   if j==255: m.strikes.append({source=boss.id,dragon=true,p=m.Dragon.DEN+Vector2(0,2.5),r=m.Dragon.BREATH_RADIUS,ends=m.Dragon.WAKE+284./30.,duration=1.25})
   if j==284: m.strikes.clear()
   if j in [284,290,296,302]:
    var dest=m.Dragon.DEN+Vector2(0,2.5+3.7*((j-284)/6))
    m.fx(m.Dragon.DEN,dest,m.Dragon.FIRE)
    m.fx(dest,dest,m.Dragon.FIRE,m.Dragon.BREATH_RADIUS)
  g.play_effects()
  w.render(m,1,DT)
  w.view_model.visible=false
  RenderingServer.force_draw(true,DT)
  await process_frame
 g.hud.visible=true

func run():
 # Keep Movie Maker advancing while another window obscures the game.
 # Draw once per simulated frame before handing it to the encoder.
 RenderingServer.render_loop_enabled=false
 seed(201)
 AudioServer.set_bus_volume_db(0,-7.)
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.graphics_notice=0
 setup()
 await view()
 setup()
 for f in 360:
  play(f)
  RenderingServer.force_draw(true,DT)
  await process_frame
 g.queue_free()
 await process_frame
 quit()
