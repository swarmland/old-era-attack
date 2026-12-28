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
 for s in [0,1,2,3]:
  start(1)
  p=Vector2(-16,0)
  if s==0:
   put(m.u[4],p+Vector2(14,-2))
   put(m.u[5],p+Vector2(17,2))
   for i in [4,5]: m.u[i].cap=150.; m.u[i].hp=44.
  if s==1:
   g.set_build(true)
   g.hud.armory_slot=1
   cursor.visible=true
   Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
   a.ammo[0]=4
  if s==2:
   put(m.u[6],p+Vector2(9,0))
   m.u[6].cap=400.
   m.u[6].hp=298.
   a.tuning[0]=1
  if s==3:
   p=Vector2(374,-240)
   target=m.u[m.crowns[1].fort.gate]
   put(m.u[5],Vector2(398,-238))
   m.u[5].cap=155.
   m.u[5].hp=55.
   a.hp=18000.
   a.cap=18000.
   m.crowns[0].fort.ready=true
   for j in 4: charge(unit("cavalry",0,p+Vector2(6+j,-2-j)),target.p)
   print("gate ",target.p)
  put(a,p)
  if s in [0,3]:
   m.command(1,m.Cmd.BUY_GUN+1,p)
   a.weapon=1
  g.camera(DT)
  for f in [144,133,97,190][s]:
   var fire=false
   var move=Vector2.ZERO
   if s==1:
    var btn=Shop.panel(g.hud).position+Shop.button(1,0 if f<34 else 2).get_center()
    aim(btn,.35)
    if f in [22,54]:
     tap()
     Shop.click(g.hud,btn)
    if f==74:
     g.set_build(false)
     cursor.visible=false
    if f==77: g.issue(m.Cmd.RELOAD,p)
    g.yaw=-PI/2+.27*smoothstep(74.,132.,f)
    g.pitch=-.16
    if f>79: move=Vector2.RIGHT
   else:
    var b=m.u[[4,4,6,5][s]]
    var q=b.p
    if s==0: q=q.lerp(m.u[5].p,smoothstep(59.,91.,f))
    if s==3: q=target.p.lerp(q,smoothstep(34.,86.,f))
    var d=q-a.p
    g.yaw=atan2(-d.x,-d.y)+.23*(1.-smoothstep(0.,27.,f))
    g.pitch=atan2(m.Gear.head_height(b)-1.65,d.length())-.085*(1.-smoothstep(0.,28.,f))
    if s==3:
     g.pitch+=.34*(1.-smoothstep(34.,86.,f))
     if f in [53,135]: g.issue(2,p)
     fire=f in [104,105,106]
     if f<33 or f>138: move=Vector2(.83,-.22)
    if s==0:
     if f in [13,122]: g.issue(2,p)
     fire=f in [35,36,37,101,102,103]
    if s==2:
     if f==9: m.command(6,1,a.p+Vector2(2,1))
     fire=f>14
     move=Vector2(.12,.63 if f<52 else -.8)
   if f%3!=0:
    g.apply_controls(1,move,-Basis.from_euler(Vector3(g.pitch,g.yaw,0)).z,fire)
    var first=m.effects.size()
    m.tick(.05)
    g.queue_effects(first)
   g.acc=-1.
   await frame()
  print("shot ",s," kills ",a.kills," health ",m.u[4].hp," ",m.u[5].hp," ",m.u[6].hp," gold ",a.gold," tuning ",a.tuning," ammo ",a.ammo)
