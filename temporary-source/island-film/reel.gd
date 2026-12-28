extends SceneTree
var g
var m
var a
var card=Control.new()
var shot=0
var frame=0
var roles=[3,0,2,1]
var durations=[300,270,300,390]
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
 if g.me>=0: g.reset()
 g.pick=roles[shot]
 g.choose_lineage([0,0,2,0][shot])
 g.start("solo",false)
 Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
 m=g.sim
 a=m.u[g.me]
 g.world.fog_time=0.
 g.hud.compact=false
 g.yaw=-PI/2
 g.pitch=-.19
 match shot:
  0:
   g.focus=Vector2(-288,156)
  1:
   place(a,Vector2(-12.,0.))
   place(m.u[4],Vector2(2,0))
   m.humans[4]=true
   m.u[4].wait=1.65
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
   g.focus=Vector2(-289.+17.*smoothstep(5.,164.,float(f))+10.*smoothstep(179.,309.,float(f)),156.-1.6*sin(t*.42))
   g.zoom=32.+4.*sin(t*.34)
   if f==40: g.issue(13,a.p)
   if f==114:
    for pt in [Vector2(-63,-5),Vector2(-64,-6),Vector2(-65,-7),Vector2(-62,4),Vector2(-64,6)]:
     pt+=Vector2(-207.,156.)
     if g.hud.Production.placement_error(m,0,6,pt)=="":
      g.issue(26,pt)
      print("BUILD ",pt)
      break
   if f==142: g.issue(21,a.p)
   if f==167: g.issue(22,a.p)
   if f==199: g.issue(1,Vector2(-260.,156.))
   if f==242: g.issue(3,Vector2(-270.,156.))
  1:
   var target=m.u[4].p
   if f in [0,78,144,235]: g.issue(10,target)
   if f==37: g.issue(1,target)
   if f==44: g.issue(2,target)
   if f in [91,222]: g.issue(0,target)
   if f==146: g.issue(3,target)
   if f==178: g.issue(1,Vector2(-6.,-4.))
   if f==196: g.issue(10,target)
  2:
   g.yaw=-PI*.5+.085*sin(t*.83)-.37*smoothstep(7.,10.,t)
   g.pitch=-.21-.185*smoothstep(1.,4.,t)+.05*sin(t*1.35)
   if f<72: move=Vector2.RIGHT
   if f==36: g.issue(g.Cmd.POWER,a.p)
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
   if f==73: g.issue(g.Cmd.EQUIP+1,boss.p)
   if f==151: g.issue(g.Cmd.EQUIP,boss.p)
   if f==216: g.issue(g.Cmd.RELOAD,boss.p)
   if f==175: g.issue(g.Cmd.JUMP,boss.p)
 if f%3!=0:
  g.apply_controls(g.me,move,-Basis.from_euler(Vector3(g.pitch,g.yaw,0)).z,fire)
  m.tick(.05)
  if shot==1 and a.counter_until>m.clock and f%6==2: print("BLOCK ",f)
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

func reveal():
 var w=g.world
 var cam=w.cam
 var at=w.pos(m.Dragon.DEN)
 g.hud.visible=false
 card.visible=false
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 w.showcase(-1,0,0.,1)
 m.effects.clear()
 var boss=m.u[m.raid.id]
 for j in 180:
  var u=j/180.
  var t=smoothstep(.1,1.,u)
  m.clock=m.Dragon.WAKE+j*DT
  m.raid.fight=true
  boss.wait=maxf(0.,3.82-j*DT)
  var angle=.84-u*1.06
  var radius=lerpf(5.8,14.8,t)
  cam.fov=43.+4.*t
  var focus=at+Vector3(0,4.26-1.24*t,2.41-2.41*t)
  cam.position=focus+Vector3(sin(angle)*radius,.52-1.84*t,cos(angle)*radius)
  cam.look_at(focus)
  w.render(m,1,DT)
  w.view_model.visible=false
  if not preview or j%15==0: await RenderingServer.frame_post_draw
 card.visible=true
 g.hud.visible=true

func voyage(fleet):
 if g.me>=0: g.reset()
 g.pick=2
 g.start("solo",false)
 Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
 var w=g.world
 var cam=w.cam
 m=g.sim
 a=m.u[2]
 g.hud.visible=false
 card.visible=false
 w.showcase(-1,0,0.,2)
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 var boats=[]
 if fleet:
  place(a,Vector2(-236,137))
  for i in 2:
   var ship=m.spawn(["transport","warship"][i],0,Vector2(-239.+4*i,139.-6*i))
   ship.face=.23
   boats.append(ship)
 else:
  place(a,Vector2(-248.,157.))
  a.face=PI*.5
 for j in 150:
  var t=j/150.
  m.clock=j*DT
  if fleet:
   for i in 2:
    var b=boats[i]
    b.p=Vector2(-239.+4*i,139.-6*i)+Vector2(2.8,12.)*t
   var at=w.pos(boats[0].p,1.42)+Vector3(1.2,0,-2.)
   cam.position=at+Vector3(-4.+5.7*t,5.5-3.2*t,11.6)
   cam.fov=46.
   cam.look_at(at)
  else:
   a.p=Vector2(-248.+t*21.,157.)
   a.goal=a.p+Vector2.RIGHT*4.
   var at=w.pos(a.p,1.3)
   cam.position=at+Vector3(-5.,1.3+4.4*t*t,1.38+1.22*t)
   cam.fov=56.
   cam.look_at(at+Vector3(1.4,0.,0.))
  w.render(m,2,DT)
  if not preview or j%15==0: await RenderingServer.frame_post_draw
 card.visible=true
 g.hud.visible=true
 g.reset()

func run():
 seed(201)
 AudioServer.set_bus_volume_db(0,-7.)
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
 card.draw.connect(title)
 await voyage(false)
 for i in 4:
  if i==1: await voyage(true)
  shot=i
  setup()
  if shot==3:
   await reveal()
   setup()
  for f in durations[shot]:
   frame=f
   play(f)
   if not preview or f%15==0: await RenderingServer.frame_post_draw
 quit()
