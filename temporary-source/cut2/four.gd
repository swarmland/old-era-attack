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
 for s in [8,9,13,16,17,18,19,20]:
  g.side=1 if s==19 else 0
  setup(1 if s in [17,18,20] else (0 if s==19 else 3) if s>=17 else 3 if s in [11,12,15] else (0 if s==13 else 2),{8:0,9:2,10:3,14:3,16:0}.get(s,0))
  var length={19:126,11:156,15:186,16:156}.get(s,96)
  p={8:Vector2(-2,0),9:Vector2(-144,53),10:Vector2(6,-15),11:Vector2(-1,0),12:Vector2(397,-240),13:Vector2(406,-240),14:Vector2(-144,42),15:Vector2(-144,42),16:Vector2(0,-46),17:Vector2(-144,53),18:Vector2(-2,0),19:Vector2(-6,0),20:Vector2(-144,42)}[s]
  g.focus=p
  if s in [8,9,10,11,14]:
   var dir=1 if s!=10 else -1
   for side in 2:
    var sign_x=dir*(side*2-1)
    for j in 3:
     var hero=m.u[side*4+j]
     put(hero,p+Vector2(sign_x*[1.6,6.,4.][j],[-.4,-2.5,1.][j]))
     hero.target=(1-side)*4
    for j in (18 if s==11 else 6):
     var b=unit(["soldier","archer","cavalry"][j%3],side,p+Vector2(sign_x*(2+j%3*1.6),j/3*1.7-4.))
     b.target=(1-side)*4
   g.hero_zoom=16.
   g.hero_distance=16.
   if s==11: g.zoom=30.
   if s==14:
    for b in m.u.values():
     if b.k=="water" and b.p==p:
      for id in b.guards: m.u[id].hp=0
      var v=unit("villager",0,p+Vector2(-9,2))
      v.manual=true
      v.job=b.id
  if s==12:
   m.crowns[0].fort.ready=true
   target=m.u[m.crowns[1].fort.gate]
   target.hp=360.
   for j in 5:
    var engine=unit("siege",0,p+Vector2(-6,j*2.4-4.8))
    m.RTS.assign(m,a,engine,m.RTS.ATTACK,target.p,target.id)
   for j in 18:
    unit(["archer","cavalry","soldier"][j%3],0,p+Vector2(-j%3*2,j/3*1.85-5.))
   for j in 3:
    put(m.u[j],p+Vector2(0,j*2-2))
    m.u[j].target=target.id
   g.zoom=34.
  if s==13:
   m.crowns[0].fort.ready=true
   m.u[m.crowns[1].fort.gate].hp=0
   for id in m.crowns[1].fort.watch: m.u[id].hp=0
   target=m.u[7]
   target.hp=545.
   for j in 3:
    put(m.u[j],p+Vector2(-j*1.5,j*1.65-1.))
    m.u[j].target=7
   g.hero_zoom=11.
   g.hero_distance=11.
  if s==15:
   g.focus=p+Vector2(-1,0)
   g.zoom=31.
   for b in m.u.values():
    if b.k=="water" and b.p==p:
     for id in b.guards: m.u[id].hp=0
     var v=unit("villager",0,p+Vector2(-2,1))
     v.manual=true
     v.job=b.id
   for j in 7:
    var kind="settlement" if j==0 else ("farm" if j==1 else "rampart")
    var q=p+[Vector2(-6,-2),Vector2(3,-4),Vector2(-8,6),Vector2(-4.4,6),Vector2(-.8,6),Vector2(2.8,6),Vector2(6.4,6)][j]
    var site=unit("foundation",0,q)
    site.r=m.STATS[kind][5]
    site.face=PI/2
    var duration=[22.,6.,8.][mini(2,j)]
    var workers=3 if j<2 else 1
    site.merge({blueprint=kind,progress=1.-workers*[1.25,3.,3.95,4.35,4.75,5.15,5.55][j]/duration,duration=duration})
    if j==1: site.progress=.05
    for k in workers:
     var v=unit("villager",0,q+Vector2.from_angle(.2+k*1.4 if j<2 else -1.5)*(site.r+.55))
     m.RTS.assign(m,a,v,m.RTS.BUILD,q,site.id)
  if s==16:
   m.clock=m.Dragon.WAKE
   m.Dragon.update(m)
   target=m.u[m.raid.id]
   for j in 3:
    put(m.u[j],p+[Vector2(-2,3),Vector2(5,6),Vector2(-3,8)][j])
    m.u[j].target=target.id
   g.hero_distance=20.
   g.hero_zoom=20.
  if s in [17,18]:
   g.hud.visible=false
   put(a,p+Vector2(-4,0))
   for j in 7:
    var ar=unit("archer",0,p+Vector2(-1.4*(j%2),j*1.1-3.3))
    var enemy=unit("soldier",1,p+Vector2(8+j%2,j-3))
    m.RTS.assign(m,a,ar,m.RTS.ATTACK,enemy.p,enemy.id)
    m.RTS.assign(m,a,enemy,m.RTS.HOLD,enemy.p,-1)
    ar.wait=j*.105
  if s==19:
   put(a,p)
   put(m.u[1],p+Vector2(-5,0))
   for j in 10:
    var b=unit("soldier",0,p+Vector2.from_angle(j*TAU/10.)*4.9)
    b.target=4
   m.command(4,2,m.u[1].p)
  if s==20:
   for b in m.u.values():
    if b.k=="water" and b.p==p:
     target=m.Gear.chest_point(b)
     for id in b.guards: m.u[id].hp=0
   put(a,target+Vector2(0,7.))
   g.yaw=0
   a.reserve[0]=12
   a.ammo[0]=4
   g.set_build(true)
   Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
  for f in length:
   if s==19:
    if f==10: m.command(4,0,p)
    if f==63: m.command(4,3,p)
    g.apply_controls(1,Vector2.ZERO,Vector3(1,-.08,0).normalized(),true)
   if s==20:
    if f==13: m.command(1,m.Cmd.TUNE,p)
    if f==31: g.set_build(false)
    if f==59: m.command(1,m.Cmd.RELOAD,p)
    g.pitch=-.19-.24*smoothstep(46.,79.,f)
    g.apply_controls(1,Vector2.UP if f>=39 and f<63 else Vector2.ZERO,-Basis.from_euler(Vector3(g.pitch,g.yaw,0)).z,false)
   var t=f/float(length)
   if s in [8,9,10,11,14]:
    for id in [1,5]:
     var b=m.u[id]
     var d=m.u[4 if id==1 else 0].p-b.p
     g.apply_controls(id,Vector2.ZERO,Vector3(d.x,-.38,d.y).normalized(),true)
    if f==8: m.command(2,1 if s==8 else 3,p)
    if f==38: m.command(0,3,p)
    if f==48: m.command(2,2 if s==8 else 1,p)
    if f==23: m.command(6,1,p)
    if f==74: m.command(4,1,p)
    if s==11:
     g.zoom=32.-11.*t
     if f==92: m.command(6,3,p)
   if s in [12,13,16]:
    var d=target.p-m.u[1].p
    g.apply_controls(1,Vector2.ZERO,Vector3(d.x,1. if s==16 else -.32,d.y).normalized(),true)
    if f==10: m.command(2,1,target.p)
    if f==9: m.command(0,3,target.p)
    if s==16 and f==55: m.command(2,0,target.p)
    if s==12: g.zoom=33.-8.*t
   if s==15: g.zoom=34.-7.*t
   finish(f)
   if s in [17,18]:
    w.view_model.visible=false
    look(w.pos(p,1.15),Vector3(4.-2.*t,1.8,6.-1.5*t) if s==17 else Vector3(-5.+2.*t,2.6,4.),42.)
   if s==16:
    g.hud.visible=false
    look(w.pos(p+Vector2(0,3.5),1.7),Vector3(10.-12.*t,4.2,12.),48.)
   RenderingServer.force_draw(true,DT)
   await process_frame
  print("done ",s," ",m.winner," ",target.hp if s==13 else 0)
 g.queue_free()
 await process_frame
 quit()
