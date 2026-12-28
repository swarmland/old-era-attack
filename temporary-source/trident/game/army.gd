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
 for s in 4:
  start([3,2,0,2][s])
  p=[Vector2(-395,240),Vector2(-144,42),Vector2(0,0),Vector2(-144,42)][s]
  g.focus=p
  var ids=PackedInt32Array()
  if s==0:
   for j in 3: unit(["stable","academy","armory"][j],0,p+Vector2(-13,j*6-6))
   m.banks[0][0]=900
   m.crowns[0].town.food=150
   g.zoom=18.
  if s==1:
   for site in m.u.values():
    if site.k=="water" and site.p==p:
     for id in site.guards:
      target=m.u[id]
      target.hp=58.
      ids.append(id)
   put(a,target.p+Vector2(-4,2))
   a.power=2.
   g.hero_zoom=13.
  if s>=2:
   put(a,p+Vector2(-4,1))
   for j in [0,1,2,4,5,6]:
    if j!=g.me: put(m.u[j],p+Vector2((-1 if j<4 else 1)*[2,6,4][j%4],[-1,1,-2][j%4]))
   for j in 22:
    var side=j%2
    charge(unit(["soldier","cavalry","archer"][j%3],side,p+Vector2((side*2-1)*(4.+j%3),j/2-5)),p)
   g.hero_zoom=18.
  g.camera(DT)
  for f in [270,122,146,163][s]:
   if s==0:
    if f<150 and f%17==5:
     var kind=[4,1,2][f/51]
     var ok=m.Production.order(m,a,kind,p)
     print("ordered ",kind," ",ok)
     if ok:
      var b=m.u[m.u.keys().back()]
      ids.append(b.id)
      hold(b)
      g.squad_ui.select(g,ids,false)
      aim(screen(b.p),1.)
      tap()
    if f>151:
     aim(screen(p+Vector2(8,0)))
     if f==166:
      tap()
      g.squad_ui.context(g,p+Vector2(13,0))
     g.focus=p+Vector2(10*smoothstep(173.,269.,f),0)
   if s==1:
    aim(screen(target.p))
    if f==7: action(10,target.p)
    if f==23: action(1,target.p)
    if f==61: action(0,p+Vector2(3,0))
    if f==80: action(10,p+Vector2(4,1))
   if s>=2:
    botshoot(1,m.u[4].p,Vector2(.1,.45))
    botshoot(5,m.u[0].p,Vector2(-.22,-.3))
    aim(screen(p))
    if f==3: action(10,p)
    if f==13: m.command(6,1,a.p)
    if f==20: m.command(0,0,p)
    if f==32: m.command(2,3,p)
    if f==48: m.command(4,1,p)
    if f==55: m.command(0,3,p)
    if f==75: m.command(6,3,p)
    if f==89: action(10,p+Vector2(3,1))
    if f==110: action(1,p+Vector2(2,0))
   await frame()
  print("done ",s," ",a.cd," ",a.gold," ",target.hp if target else 0)
