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
 for idx in [0,2,4,6]:
  m.u[idx].level=14
  m.u[idx].ranks.assign([4,4,4,2])
  m.u[idx].points=0
 for idx in [1,5]:
  m.u[idx].gold=800
  m.command(idx,m.Cmd.BUY_GUN,m.u[idx].p)
  m.u[idx].weapon=0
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
 seed(519)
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
 for s in [0,1]:
  start(3 if s==0 else 2,0 if s==0 else 3)
  p=Vector2(-375,240) if s==0 else Vector2(-144,52)
  g.focus=p
  g.zoom=35.
  var ids=PackedInt32Array()
  for side in 2:
   var k=side*2-1
   for j in 3:
    put(m.u[4*side+j],p+Vector2(k*[5,10,7][j],[0,-2,2][j]))
   for j in (60 if s==0 else 12):
    var col=j%5
    var kind=["cavalry","cavalry","soldier","archer","archer"][col]
    var b=unit(kind,side,p+Vector2(k*(6.8+col*1.9),((j/5)-5.5)*1.35 if s==0 else j/5*2.-2))
    charge(b,p-Vector2(k*10,0))
    if side==0 and col<2: ids.append(b.id)
  if s==0: g.squad_ui.select(g,ids,false)
  g.camera(DT)
  for f in 126:
   botshoot(5,m.u[0].p)
   botshoot(1,m.u[4].p)
   aim(screen(p+Vector2(2,0)))
   if f==4:
    m.command(0,10,p+Vector2(4,0))
    m.command(4,10,p-Vector2(4,0))
    if s==0:
     tap()
     g.squad_ui.context(g,p+Vector2(7,0),true)
    else: action(10,p+Vector2(-3,-2))
   if s==0:
    if f==18: m.command(2,1,p)
    if f==40: m.command(6,1,p)
    if f==32: g.zoom=32.
    if f==54: g.zoom=29.
    if f==72: g.zoom=26.
    g.focus.x+=.024
   else:
    if f==12: action(3,p+Vector2(-.3,-2.8))
    if f==45: action(10,p+Vector2(-2,3))
    if f==61: action(1,p)
   if f==31: m.command(0,3,p)
   if f==52: m.command(4,1,p)
   await frame()
  print("done ",s," ",a.cd)
