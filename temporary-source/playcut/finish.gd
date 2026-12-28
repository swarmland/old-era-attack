extends SceneTree
const DT=1./30.
const Shop=preload("res://shooter_hud.gd")
var g
var m
var w
var a
var p
var target
var cursor
var pointer=Vector2(710,450)
var click_age=100
var origin
var cam
func _initialize(): run.call_deferred()
func put(b,q):
 b.p=q
 b.goal=q
 b.target=-1
func unit(kind,t,q):
 return m.spawn(kind,t,q)
func start(role,race=0):
 if g.me>=0: g.reset()
 g.side=0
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
 m.clock=42.
 g.hud.visible=true
 g.hero_distance=16.
 g.hero_zoom=16.
 g.zoom=22.
 a.gold=360
 target=null
 cursor.visible=role!=1
 pointer=Vector2(680,370)
 click_age=100
func screen(q):
 return cam.unproject_position(w.pos(q))
func aim(pixel,rate=.32):
 pointer=pointer.lerp(pixel,rate).clamp(Vector2(12,12),g.hud.size-Vector2(30,42))
 var motion=InputEventMouseMotion.new()
 motion.position=pointer
 motion.global_position=pointer
 root.push_input(motion,true)
 cursor.position=pointer
func tap():
 click_age=0
 origin=pointer
func draw_pointer():
 if click_age<10:
  cursor.draw_arc(origin-pointer,8+click_age*2,0,TAU,32,Color(1,.85,.44,1.-click_age*.1),2.5,true)
 var pts=PackedVector2Array([Vector2.ZERO,Vector2(4,26),Vector2(10,19),Vector2(16,31),Vector2(21,28),Vector2(15,16),Vector2(25,15),Vector2.ZERO])
 cursor.draw_colored_polygon(pts.slice(0,7),Color("ffefbc"))
 cursor.draw_polyline(pts,Color("14202c"),2.6,true)
func action(code,q):
 aim(screen(q),1.)
 tap()
 g.issue(code,q)
func run():
 RenderingServer.render_loop_enabled=false
 seed(504)
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.set_graphics(3)
 g.sound.score.level=0
 var layer=CanvasLayer.new()
 layer.layer=90
 root.add_child(layer)
 cursor=Node2D.new()
 layer.add_child(cursor)
 cursor.draw.connect(draw_pointer)
 await film()
 g.queue_free()
 await process_frame
 quit()
func frame():
 click_age+=1
 cursor.queue_redraw()
 g._process(DT)
 RenderingServer.force_draw(true,DT)
 await process_frame
func hold(b):
 m.RTS.assign(m,m.u[3+b.t*4],b,m.RTS.HOLD,b.p,-1)
func charge(b,q):
 m.RTS.assign(m,m.u[3+b.t*4],b,m.RTS.MARCH,q,-1)
func select_box(f,left,right,dest):
 var ui=g.squad_ui
 var first=screen(left)
 var last=screen(right)
 if f<4: aim(first,1.)
 if f==4:
  ui.drag=true
  ui.start=first
  ui.previous=PackedInt32Array()
 if f>=4 and f<=20:
  aim(first.lerp(last,smoothstep(4.,20.,f)),1.)
  ui.end=pointer
 if f==20:
  ui.ids=ui.box_members(g)
  ui.drag=false
  print("selection ",ui.ids.size())
 if f>20: aim(screen(dest))
 if f==33:
  tap()
  ui.context(g,dest)
func botshoot(id,q,move=Vector2.ZERO,height=-.4):
 var d=q-m.u[id].p
 g.apply_controls(id,move,Vector3(d.x,height,d.y).normalized(),true)
func film():
 for s in [1,4,5]:
  start([3,0,2,3,1,1][s],3 if s==2 else 0)
  p=[Vector2(397,-240),Vector2(408,-240),Vector2(-144,42),Vector2(-144,42),Vector2(0,-46),Vector2(-15,0)][s]
  g.focus=p
  var length=[96,96,96,186,156,96][s]
  var ids=PackedInt32Array()
  if s in [0,1]:
   m.crowns[0].fort.ready=true
   target=m.u[m.crowns[1].fort.gate]
   target.hp=520.
   for j in 6:
    var b=unit("siege",0,p+Vector2(-10,j*2-5))
    m.RTS.assign(m,a,b,m.RTS.ATTACK,target.p,target.id)
    ids.append(b.id)
   for j in 14:
    charge(unit("cavalry" if j%2 else "soldier",0,p+Vector2(-5-j%3,j/3*2-4)),p+Vector2(6,0))
   for j in 3:
    put(m.u[j],p+Vector2(-4-j,2-j*2))
    m.u[j].target=target.id
   g.zoom=29.
   if s==0: g.squad_ui.select(g,ids,false)
   if s==1:
    target.hp=0
    for id in m.crowns[1].fort.watch: m.u[id].hp=0
    target=m.u[7]
    target.hp=416.
    put(a,p-Vector2(4.6,0))
    put(m.u[2],p-Vector2(5,2))
    put(m.u[1],p-Vector2(4,-2))
    g.hero_zoom=14.
  if s in [2,3]:
   for b in m.u.values():
    if b.k=="water" and b.p==p:
     target=b
     for id in b.guards: m.u[id].hp=0
     var v=unit("villager",0,p+Vector2(-10 if s==2 else -2,1))
     v.manual=true
     v.job=b.id
  if s==2:
   for j in [0,1,2,4,5,6]:
    put(m.u[j],p+Vector2((-1 if j<4 else 1)*[3,6,5][j%4],[-1,2,1][j%4]))
   for j in 16:
    var side=j%2
    charge(unit("archer" if j%3 else "soldier",side,p+Vector2((side*2-1)*(5.+j%3),j/2-4)),p)
   g.hero_distance=18.
   g.hero_zoom=18.
  if s==3:
   g.zoom=29.
   for j in 7:
    var kind="settlement" if j==0 else ("farm" if j==1 else "rampart")
    var q=p+[Vector2(-6,-2),Vector2(3,-4),Vector2(-8,6),Vector2(-4.4,6),Vector2(-.8,6),Vector2(2.8,6),Vector2(6.4,6)][j]
    var site=unit("foundation",0,q)
    site.r=m.STATS[kind][5]
    site.face=PI/2
    var duration=[22.,6.,8.][mini(2,j)]
    var workers=3 if j==0 else 2 if j==1 else 1
    site.merge({blueprint=kind,progress=1.-workers*[1.1,2.62,3.35,3.95,4.45,5.,5.55][j]/duration,duration=duration})
    for k in workers:
     var v=unit("villager",0,q+Vector2.from_angle(.2+k*1.4 if j<2 else -1.5)*(site.r+.55))
     m.RTS.assign(m,a,v,m.RTS.BUILD,q,site.id)
     ids.append(v.id)
   g.squad_ui.select(g,ids,false)
  if s==4:
   m.clock=m.Dragon.WAKE
   m.Dragon.update(m)
   target=m.u[m.raid.id]
   target.hp=975.
   put(a,p+Vector2(-4,13))
   put(m.u[0],p+Vector2(-3,5))
   put(m.u[2],p+Vector2(7,6))
   m.u[0].target=target.id
   m.u[2].target=target.id
   a.tuning[0]=2
  if s==5:
   put(a,p)
   a.weapon=2
   a.tuning[2]=3
   for j in 18:
    var b=unit("soldier" if j%3 else "archer",1,p+Vector2(14+j%4,(j/4-2)*1.25))
    charge(b,p)
  g.camera(DT)
  for f in length:
   if s in [0,1]:
    botshoot(1,target.p)
    aim(screen(target.p))
    if f==8:
     if s==0:
      tap()
      g.squad_ui.context(g,target.p)
     else: action(10,target.p)
    if f==17: m.command(2,1,target.p)
    if f==27: m.command(0,3,target.p)
    if s==0: g.focus.x+=.065
    if s==1 and f==28: g.hero_zoom=11.
   if s==2:
    botshoot(1,m.u[4].p,Vector2(0,-.52))
    botshoot(5,a.p,Vector2(-.5,.25))
    aim(screen(p))
    if f==4: action(3,p)
    if f==10: m.command(0,0,p)
    if f==16: m.command(6,1,a.p)
    if f==22: m.command(0,3,p)
    if f==37: action(10,p+Vector2(-2,-3))
    if f==57: action(1,p)
   if s==3:
    var q=p+Vector2(-6,-2) if f<40 else p+Vector2(3,-4) if f<83 else p+Vector2(-8+14.4*smoothstep(95.,164.,f),6)
    aim(screen(q),.16)
    if f==41: g.squad_ui.select(g,ids.slice(3,5),false)
    if f==86: g.squad_ui.select(g,ids.slice(5),false)
    g.focus=p+Vector2(-2.+3.*smoothstep(20.,77.,f),-2.+5.*smoothstep(66.,116.,f))
   if s>=4:
    var move=Vector2.ZERO
    var fire=true
    if s==4:
     var d=p-a.p
     g.yaw=atan2(-d.x,-d.y)
     g.pitch=atan2(1.1,d.length())
     move=Vector2(.8,-.5) if f<51 else Vector2(-1,.1) if f<85 else Vector2(.82,-.1)
     if f==10: m.command(0,3,p)
     if f==49: m.command(2,1,p)
     if f==93: g.issue(m.Cmd.JUMP,p)
    else:
     g.yaw=-PI/2+.14*(1.-smoothstep(0.,14.,f))-.14*smoothstep(47.,91.,f)
     g.pitch=-.065-.16*smoothstep(20.,65.,f)
     fire=f in [14,15] or f>55
     if f==25: g.issue(m.Cmd.JUMP,p)
     if f>28: move=Vector2(.86,.14)
    if f%3!=0:
     g.apply_controls(1,move,-Basis.from_euler(Vector3(g.pitch,g.yaw,0)).z,fire)
     var first=m.effects.size()
     m.tick(.05)
     g.queue_effects(first)
    g.acc=-1.
   await frame()
   if target and target.hp<=0 and f%5==0: print("killed ",f)
  print("done ",s," result ",m.winner," hp ",target.hp if target else 0," owner ",target.get("owner",-1) if target else -1," gold ",a.gold)
