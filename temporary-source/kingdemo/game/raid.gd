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
 for s in 3:
  start([1,3,0][s])
  m.crowns[0].fort.ready=true
  p=[Vector2(-15,0),Vector2(396,-240),Vector2(410,-240)][s]
  target=m.u[m.crowns[1].fort.gate]
  g.focus=p
  var ids=PackedInt32Array()
  if s==0:
   put(a,p)
   m.command(1,m.Cmd.BUY_GUN+2,p)
   a.weapon=2
   a.tuning[2]=3
   for j in 18:
    var b=unit("soldier" if j%3 else "archer",1,p+Vector2(14+j%4,(j/4-2)*1.25))
    charge(b,p)
  if s==1:
   g.zoom=26.
   target.hp=920.
   for j in 5:
    var b=unit("siege",0,p+Vector2(-9,j*2-4))
    m.RTS.assign(m,a,b,m.RTS.ATTACK,target.p,target.id)
    ids.append(b.id)
   for j in 20: charge(unit("cavalry" if j%2 else "soldier",0,p+Vector2(-6-j%3,j/3*1.5-4)),p+Vector2(10,0))
   for j in 3: put(m.u[j],p+Vector2(-4-j,2-j*2))
   g.squad_ui.select(g,ids,false)
  if s==2:
   target.hp=0
   put(a,p-Vector2(7,0))
   put(m.u[2],p-Vector2(6,3))
   put(m.u[1],p-Vector2(6,-3))
   put(m.u[4],p+Vector2(2,-1))
   for j in 19:
    var side=0 if j<6 else 1
    charge(unit("soldier" if j%4 else "archer",side,p+Vector2((side*2-1)*(3+j%3),j%7-3)),p-Vector2(side*3,0))
   g.hero_zoom=17.
   target=m.u[7]
   target.hp=180.
  g.camera(DT)
  for f in (102 if s==0 else (191 if s==1 else 258)):
   if s==0:
    g.yaw=-PI/2+.14*(1.-smoothstep(0.,14.,f))-.14*smoothstep(47.,91.,f)
    g.pitch=-.065-.16*smoothstep(20.,65.,f)
    if f==25: g.issue(m.Cmd.JUMP,p)
    if f%3!=0:
     g.apply_controls(1,Vector2(.86,.14) if f>28 else Vector2.ZERO,-Basis.from_euler(Vector3(g.pitch,g.yaw,0)).z,f in [14,15])
     var first=m.effects.size()
     m.tick(.05)
     g.queue_effects(first)
    g.acc=-1.
   if s==1:
    g.focus.x=393.+11.*smoothstep(12.,175.,f)
    botshoot(1,target.p)
    aim(screen(target.p))
    if f==18:
     tap()
     g.squad_ui.context(g,target.p)
    if f==46: m.command(2,1,target.p)
    if f==81: m.command(0,3,target.p)
   if s==2:
    aim(screen(target.p))
    if f==4: action(10,p)
    if f==20: action(2,p)
    if f==42: action(0,p)
    if f==66: action(3,p)
    if f==93: m.command(2,1,p)
    if f==102: action(10,target.p)
    if f>105: botshoot(1,target.p)
    if f==143: action(1,target.p)
    if f==159: m.command(2,3,target.p)
    if f==171: action(10,target.p)
   await frame()
   if f%30==0: print(s," ",f," hp ",target.hp," cd ",a.cd," gold ",a.gold," victory ",m.winner)
