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
func maporder(q):
 var e=InputEventMouseButton.new()
 e.button_index=2
 e.pressed=true
 e.position=g.hud.atlas.project(q)
 aim(e.position,1.)
 tap()
 print("map ",g.map_input(e)," goal ",a.goal)
func film():
 for s in [0,2,4,1]:
  start([0,2,2,2,0][s],[0,0,3,0,1][s])
  p=[Vector2(-3,0),Vector2(-144,54),Vector2(-377,240),Vector2(-145,37),Vector2(-142,33)][s]
  put(a,p+Vector2(-12 if s==0 else -8,0 if s in [0,4] else 2))
  g.hero_zoom=20. if s in [0,4] else 16.
  g.hero_distance=g.hero_zoom
  g.camera(DT)
  for id in [0,1,2,4,5,6]:
   if id==g.me: continue
   var side=-1 if id<4 else 1
   var role=id%4
   var q=p+Vector2(side*[4,7,6][role],[-1,1.6,-2.][role])
   if s==0 and id<4: q.x-=12.
   if s==0 and id==5: q=p+Vector2(3,-1)
   put(m.u[id],q)
  m.u[6].lineage=0
  m.u[4].lineage=1
  if s==4:
   m.u[5].hp=186.
   m.u[4].hp=390.
   m.u[6].hp=322.
   for purchase in 3: m.command(g.me,m.Cmd.POWER,a.p)
  if s==0:
   for purchase in 3: m.command(g.me,m.Cmd.POWER,a.p)
  for side in 2:
   var sign_x=2*side-1
   for j in (18 if s==4 else (10 if side==1 else 6)):
    var q=p+Vector2(sign_x*(4.+j%3*1.8),j/3*1.45-2.5)
    if s==0 and side==0: q.x-=12.
    var b=unit(["soldier","archer","cavalry"][j%3],side,q)
    if s==0 and side==1:
     hold(b)
     target=b
    else: charge(b,p-Vector2(sign_x*10,0))
  var length=[216,96,96,96,186][s]
  var traveled=0.
  for f in length:
   var old=a.p
   var t=f/float(length)
   botshoot(5,a.p,Vector2(0,sin(f*.09))*.45)
   botshoot(1,m.u[4].p,Vector2(1,.3) if f<40 else Vector2(0,.6))
   if s==0:
    if f<16: aim(g.hud.atlas.project(p+Vector2(2,0)),.26)
    if f==16: maporder(p+Vector2(2,0))
    if f>16: aim(screen(p+Vector2(3.,0.)),.23)
    if f==29: action(10,p+Vector2(-2.,-1.))
    if f==40: action(2,m.u[5].p)
    if f==54: action(10,p+Vector2(2,.5))
    if f==69: m.command(6,1,a.p)
    if f==77: g.hero_zoom=16.
    if f==85: action(10,m.u[5].p)
    if f==95: action(0,a.p)
    if f==98: m.command(2,2,p)
    if f==115: m.command(6,0,p)
    if f==120: action(10,p+Vector2(4,1))
    if f==140: action(1,a.p)
    if f==153: action(3,p+Vector2(5,0))
    if f==166: g.hero_zoom=14.
    if f==181: action(10,p+Vector2(4,-1))
   else:
    if f==1:
     m.command(4,10,p-Vector2(6,0))
     if s!=4: m.command(0,10,p+Vector2(5,1))
    if f==22: m.command(6,1,a.p)
    if f==3 and s==4: m.command(2,3,p+Vector2(4,1))
    if f==35: m.command(4,2,p-Vector2(3,1))
    if f==42: m.command(4,1,p-Vector2(4,0),PackedVector2Array([p-Vector2(5,-1),p+Vector2(2,0)]))
    if f==62 and s!=4: m.command(0,3,p)
    if s in [1,2]:
     aim(screen(p+Vector2(1,-.5)),.24)
     if f==3: action(10,p+Vector2(-4,-2))
     if f==20: action(1 if s==1 else 3,p+Vector2(-1,0))
     if f==51: action(10,p+Vector2(-2,2))
     if f==61: action(2 if s==1 else 1,p)
    if s==3:
     aim(screen(p),.3)
     if f==3: action(3,p)
     if f==58: action(10,p+Vector2(-1,-.5))
     if f==72: action(3,p)
     if f==76: action(1,p)
    if s==4:
     var q=p+Vector2(6,1)
     aim(screen(q),.24)
     if f==4: action(0,a.p)
     if f==9: action(10,p+Vector2(-1,0))
     if f==57: m.command(2,3,p)
     if f==59: m.command(2,1,p)
     if f==29: action(2,p+Vector2(4,0))
     if f==33: action(3,q)
     if f==40: action(10,m.u[5].p)
     if f==55:
      tap()
      g.issue(1,p,PackedVector2Array([p+Vector2(5,-1),p-Vector2(2,0),p+Vector2(3,2)]))
     if f==60: g.hero_zoom=16.
     if f==66: m.command(6,3,p)
     if f==70: action(10,p-Vector2(4,0))
     if f==89: m.command(2,0,p)
     if f==98: action(10,m.u[6].p)
     if f==108: g.hero_zoom=21.
     if f==133: m.command(6,3,p)
     if f==142: action(10,m.u[5].p)
     if f==152: m.command(2,0,a.p)
   await frame()
   traveled+=a.p.distance_to(old)
  print("scene ",s," traveled ",traveled," final ",a.p," kills ",a.kills," cd ",a.cd)
