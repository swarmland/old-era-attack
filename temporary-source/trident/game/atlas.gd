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
 trace()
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
var routes=[]
var prog=0.
func trace():
 for r in routes:
  var pts=r[0]
  var tint=r[1]
  for j in range(1,pts.size()):
   var start_pt=g.hud.atlas.project(pts[j-1])-pointer
   var t=clampf(prog*(pts.size()-1)-j+1,0,1)
   if t<=0: break
   var pt=start_pt.lerp(g.hud.atlas.project(pts[j])-pointer,t)
   cursor.draw_line(start_pt,pt,Color("09111e"),8,true)
   cursor.draw_line(start_pt,pt,tint,4,true)
   cursor.draw_circle(start_pt,5,tint)
   if t<1 or j==pts.size()-1:
    cursor.draw_circle(pt,7,tint)
    cursor.draw_arc(pt,12+sin(prog*26)*3,0,TAU,50,tint,2.5,true)
func film():
 start(3)
 g.set_roster(true)
 g.camera(DT)
 for f in 103:
  aim(Vector2(850,300+250*smoothstep(3.,90.,f)))
  await frame()
 g.set_roster(false)
 g.set_map(true)
 var blue=Color("5eeeff")
 var red=Color("ff7759")
 var gold=Color("ffdc71")
 var home=Vector2(-412,240)
 var foe=-home
 for s in 4:
  if s==0: routes=[[[home,Vector2(-327,217),Vector2(-267,184),Vector2(-213,158)],blue],[[foe,Vector2(334,-166),Vector2(281,-118),Vector2(225,-79)],red]]
  if s==1: routes=[[[home,Vector2(-431,141),Vector2(-442,72),Vector2(-432,-18)],blue],[[foe,Vector2(326,-265),Vector2(260,-290),Vector2(148,-308)],red]]
  if s==2: routes=[[[Vector2(0,4),Vector2(-92,-2),Vector2(-186,-132),Vector2(-235,-190),Vector2(-352,-291),Vector2(-455,-322)],gold]]
  if s==3:
   routes=[]
   g.toggle_water()
  for f in [212,144,171,130][s]:
   prog=smoothstep(56. if s==0 else 12.,[175.,119.,138.,112.][s],f)
   var q=Vector2(-144,42)
   if s<3:
    var way=routes[0][0]
    var seg=prog*(way.size()-1)
    var i=mini(int(seg),way.size()-2)
    q=way[i].lerp(way[i+1],seg-i)
   else: q=q.lerp(Vector2(139,-52),prog)
   aim(g.hud.atlas.project(q)+Vector2(12,10),.18)
   await frame()
  print("map ",s," ",g.hud.atlas.bounds)
