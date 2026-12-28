extends SceneTree
const DT=1./30.
var g
var m
var a
var p
var target
var w
var cam
func _initialize(): run.call_deferred()
func put(b,q):
 b.p=q
 b.goal=q
 b.target=-1
func unit(kind,t,q):
 return m.spawn(kind,t,q)
func look(q,offset,angle):
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 cam.near=.12
 cam.fov=angle
 cam.position=q+offset
 cam.look_at(q)
func setup(role,race):
 if g.me>=0: g.reset()
 g.pick=role
 g.choose_lineage(race)
 g.start("solo",false)
 g.graphics_notice=0.
 g.address.visible=false
 Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
 m=g.sim
 w=g.world
 cam=w.cam
 a=m.u[g.me]
 for i in 8: m.humans[i]=true
 m.clock=40.
 g.hud.visible=true
 g.hero_distance=13.
 g.hero_zoom=13.
 g.zoom=26.
 a.gold=360
 target=null
func finish(f):
 if f%3!=0: m.tick(.05)
 g.acc=-1.
 g._process(DT)
func run():
 RenderingServer.render_loop_enabled=false
 seed(439)
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.set_graphics(3)
 g.sound.score.level=0
 for s in [0,1,4,5,6,7]:
  setup([3,3,3,1,1,1,1,0][s],0)
  p=Vector2(-12,0)
  if s==0:
   p=Vector2(-392,224)
   g.hud.visible=false
   for j in 2:
    var farm=unit("farm",0,p+Vector2(-3+j*7,0))
    farm.staffed=true
    for k in 4:
     var v=unit("villager",0,farm.p+Vector2(-1.4+k,3.2+k*.6))
     v.job=farm.id
     v.manual=true
   for j in 5:
    var v=unit("villager",0,p+Vector2(-5+j*2,5))
    m.RTS.assign(m,a,v,m.RTS.MOVE,p+Vector2(5-j*2,-5),-1)
  if s==1:
   p=Vector2(-128,35)
   g.hud.visible=false
   for j in 8:
    var ar=unit("archer",0,p+Vector2(-2*(j%2),j-3.5))
    var enemy=unit("soldier",1,p+Vector2(10+j%2,j-3.5))
    ar.target=enemy.id
    enemy.target=ar.id
  if s==2:
   p=Vector2(-397,240)
   g.hud.visible=false
   for j in 3:
    unit("siege",0,p+Vector2(4,j*3-3))
    unit("soldier",1,p+Vector2(15,j*2-2))
  if s==3:
   a.weapon=2
   g.yaw=-PI/2
   g.pitch=-.04
   for j in 15:
    var b=unit("soldier" if j%4 else "archer",1,p+Vector2(11+j%3,(j/3-2)*1.1))
    b.wait=2.
    b.stun_until=m.clock+1.45
  if s==4:
   target=m.u[m.crowns[1].fort.gate]
   p=target.p-Vector2(14,0)
   m.command(1,m.Cmd.BUY_GUN+1,p)
   a.weapon=1
   g.yaw=-PI/2
  if s==5:
   for b in m.u.values():
    if b.k=="water" and b.p==Vector2(-144,42):
     target=m.Gear.chest_point(b)
     for id in b.guards:
      if m.u.has(id): m.u[id].hp=0
   p=target+Vector2(0,6.7)
   g.yaw=0
   g.pitch=-.25
   a.reserve[0]=12
   a.ammo[0]=4
   g.set_build(true)
   Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
  if s==6:
   target=m.u[4]
   target.lineage=0
   put(target,p+Vector2(6,0))
   g.yaw=-PI/2
   g.pitch=-.065
  if s==7:
   put(m.u[5],p+Vector2(-5,0))
   for j in 9:
    var b=unit("soldier",1,p+Vector2.from_angle(j*TAU/9.)*4.6)
    b.target=0
   m.command(0,2,m.u[5].p)
  if s>=3: put(a,p)
  g.focus=p
  var length=126 if s==7 else 96
  for f in length:
   var t=f/float(length)
   if s==0:
    g.focus=p+Vector2(-3.+6*t,1.5)
    g.zoom=26.-7.*t
   if s==3:
    if f==16: m.Shooter.throw_orb(m,a,false)
    g.pitch=-.04-.12*smoothstep(.2,.6,t)
   if s==4:
    g.pitch=atan2(m.Garrison.deck(target)+1.67-1.62,14.)-.075*(1.-smoothstep(.04,.46,t))
    if f==20: m.command(1,2,p)
    if f==51: print("guard alive ",target.has("crew"))
    if f==77: a.scope=false
   if s==5:
    if f==13: m.command(1,m.Cmd.TUNE,p)
    if f==32: g.set_build(false)
    if f==58: m.command(1,m.Cmd.RELOAD,p)
    g.pitch=-.21-.19*smoothstep(.33,.66,t)
   if s==6 and f==22: m.command(4,2,p)
   if s in [3,4,5,6]:
    var fire=(s==4 and f in [48,49]) or (s==6 and f>=5)
    g.apply_controls(1,Vector2.UP if s==5 and f>=32 and f<55 else Vector2.ZERO,-Basis.from_euler(Vector3(g.pitch,g.yaw,0)).z,fire)
   if s==7:
    if f==12: m.command(0,0,p)
    if f==63: m.command(0,3,p)
    g.apply_controls(5,Vector2.ZERO,Vector3(1,-.08,0).normalized(),true)
   finish(f)
   if s==0: look(w.pos(p,1.),Vector3(9.-8.*t,8.-3.*t,12.),47.)
   if s==1: look(w.pos(p+Vector2(0,0),1.2),Vector3(5.-3.*t,2.8,7.),40.)
   if s==2: look(w.pos(p,2.4),Vector3(13.-3.*t,5.,9.-5.*t),49.)
   RenderingServer.force_draw(true,DT)
   await process_frame
  print("done ",s," ",a.get("caches",{})," ",a.get("ammo",[]))
 g.queue_free()
 await process_frame
 quit()
