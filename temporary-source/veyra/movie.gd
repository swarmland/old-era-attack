extends SceneTree
var g
var m
var a
var card=Control.new()
var shot=0
var frame=0
var roles=[3,0,2,1]
var durations=[300,300,330,330]
var preview=false
const DT=1./30.
func _initialize(): run.call_deferred()

func title():
 var mid=card.size.x*.5
 var y=card.size.y-208
 var name=["KING","WARRIOR","WIZARD","SHOOTER"][shot]
 var alpha=1.-smoothstep(46.,69.,float(frame))
 if alpha<=0.: return
 var gold=Color("f8c573")
 var pale=Color("fff4d8")
 var ink=Color("071423")
 ink.a=alpha*.93
 pale.a=alpha
 gold.a=alpha
 card.draw_rect(Rect2(mid-189,y-45,378,88),ink)
 for s in [-1.,1.]:
  card.draw_line(Vector2(mid-189,y+s*43),Vector2(mid+189,y+s*43),gold,1.5)
 card.draw_string(g.hud.bold,Vector2(mid-180,y-17),"C R O W N F A L L     /     0"+str(shot+1),HORIZONTAL_ALIGNMENT_CENTER,360,14,gold)
 card.draw_string(g.hud.title,Vector2(mid-180,y+25),name,HORIZONTAL_ALIGNMENT_CENTER,360,39,pale)

func place(b,p):
 b.p=p
 b.goal=p
 b.target=-1

func setup():
 if shot: g.reset()
 g.pick=roles[shot]
 g.choose_lineage([0,1,2,0][shot])
 g.start("solo",false)
 Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
 m=g.sim
 a=m.u[g.me]
 g.world.fog_time=0.
 g.hud.compact=shot!=0
 g.yaw=-PI/2
 g.pitch=-.19
 match shot:
  0:
   g.focus=Vector2(-81,0)
  1:
   place(a,Vector2(-12.,0.))
   place(m.u[4],Vector2(5,0))
   place(m.u[2],Vector2(-12,2))
   place(m.u[6],Vector2(8,-1.8))
   for k in 4:
    m.spawn("soldier",0,Vector2(-9.-k*.9,1.6-k))
    m.spawn("soldier",1,Vector2(4.+k*.9,1.6-k))
   g.focus=a.p
  2:
   place(a,Vector2(-16.,.5))
   place(m.u[4],Vector2(4.5,.2))
   m.humans[4]=true
   place(m.u[0],Vector2(-15.,-1.4))
   for k in 3: m.spawn("soldier",1,Vector2(11.+k*2.,1.-k))
  3:
   m.clock=m.Dragon.WAKE
   m.Dragon.update(m)
   place(a,Vector2(1.,-30.))
   place(m.u[0],Vector2(-5.,-34.))
   place(m.u[2],Vector2(6.,-32.))
   g.yaw=.065
   g.pitch=.061
 print("ROLE ",shot," at ",Engine.get_frames_drawn())

func play(f):
 var move=Vector2.ZERO
 var fire=false
 var t=f/30.
 match shot:
  0:
   g.focus=Vector2(-82.+17.*smoothstep(5.,164.,float(f))+10.*smoothstep(179.,309.,float(f)),-1.6*sin(t*.42))
   g.zoom=26.+5.*sin(t*.34)
   if f==40: g.issue(13,a.p)
   if f==114:
    for pt in [Vector2(-63,-5),Vector2(-64,-6),Vector2(-65,-7),Vector2(-62,4),Vector2(-64,6)]:
     if g.hud.Production.placement_error(m,0,6,pt)=="":
      g.issue(26,pt)
      print("BUILD ",pt)
      break
   if f==142: g.issue(21,a.p)
   if f==167: g.issue(22,a.p)
   if f==199: g.issue(1,Vector2(-53.,0))
   if f==242: g.issue(3,Vector2(-63.,0))
  1:
   var target=m.u[4].p
   if f in [0,78,144,235]: g.issue(10,target)
   if f==39: g.issue(1,target)
   if f==68: g.issue(2,a.p)
   if f in [93,225]: g.issue(0,target)
   if f==146: g.issue(3,target)
   if f==277: g.issue(1,target)
  2:
   g.yaw=-PI*.5+.085*sin(t*.83)-.37*smoothstep(7.,10.,t)
   g.pitch=-.21-.185*smoothstep(1.,4.,t)+.05*sin(t*1.35)
   if f<72: move=Vector2.RIGHT
   if f==51: g.issue(2,Vector2(-1.4,-1.45))
   if f in [94,289]: g.issue(1,m.u[4].p)
   if f==141: g.issue(0,a.p)
   if f==201: g.issue(3,Vector2(8.7,.3))
   if f>215 and f<266: move=Vector2(.38,-.44)
   fire=f>75 and f<199
  3:
   var boss=m.u[m.raid.id]
   var delta=boss.p-a.p
   g.yaw=lerp_angle(g.yaw,atan2(-delta.x,-delta.y),.19)
   g.pitch=lerpf(g.pitch,atan2(1.25,delta.length()),.16)
   if f<33: move=Vector2.UP
   if f>92 and f<122: move=Vector2.RIGHT
   if f>168 and f<212: move=Vector2.LEFT
   fire=f>26
   if f==74: g.issue(0,boss.p)
 if f%3!=0:
  g.apply_controls(g.me,move,-Basis.from_euler(Vector3(g.pitch,g.yaw,0)).z,fire)
  m.tick(.05)
 if f%10==0:
  var event=InputEventMouseMotion.new()
  event.position=Vector2(370.,329.)
  root.push_input(event,true)
 g.acc=-1.
 g._process(DT)
 g.world.stable_time=0.
 g.world.slow_time=0.
 if f%30==0: print("FRAME ",shot," ",f," ",a.p," ",a.hp," ",a.cd," ",m.notices," ",m.u[4].p)
 card.queue_redraw()

func run():
 seed(201)
 preview="preview" in OS.get_cmdline_user_args()
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.set_graphics(3)
 g.graphics_notice=0
 root.add_child(card)
 card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 card.mouse_filter=Control.MOUSE_FILTER_IGNORE
 shot=3
 setup()
 g.hud.visible=false
 var w=g.world
 var cam=w.cam
 var at=w.pos(m.Dragon.DEN)
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 w.showcase(-1,0,0.,1)
 m.effects.clear()
 for j in 210:
  var u=j/210.
  var t=smoothstep(0.,1.,u)
  m.clock=m.Dragon.WAKE+j/30.
  var angle=1.06-u*1.22
  var radius=lerpf(5.5,14.6,t)
  cam.fov=43.+4.*t
  var focus=at+Vector3(0,4.22-1.03*t,2.34-2.34*t)
  cam.position=focus+Vector3(sin(angle)*radius,.54-1.95*t,cos(angle)*radius)
  cam.look_at(focus)
  w.render(m,1,.033)
  w.view_model.visible=false
  await RenderingServer.frame_post_draw
  if j in [53,103,169,200]: root.get_texture().get_image().save_png("res://.tmp/veyra/poster"+str(j)+".png")
 for f in 240:
  frame=f
  play(f)
  cam.fov=51.
  var angle=-.95+f*.005
  cam.position=at+Vector3(sin(angle)*12.,2.26+f*.008,cos(angle)*12.)
  cam.look_at(at+Vector3(0,3.,1.7))
  w.view_model.visible=false
  await RenderingServer.frame_post_draw
 quit()
