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
 for s in [0,1,2,3,4,5]:
  start(3 if s<3 else 1)
  p=[Vector2(-394,224),Vector2(-3,0),Vector2(-395,240),Vector2(-18,0),Vector2(384,-240),Vector2(-144,42)][s]
  g.focus=p
  if s==0:
   g.zoom=20.
   for j in 2:
    var farm=unit("farm",0,p+Vector2(-5+j*6,-4))
    farm.crop=50
    var v=unit("villager",0,farm.p+Vector2(2,3))
    m.Pop.assign_farmer(m,a,farm,[v])
   target=unit("gold",2,p+Vector2(6,1))
   for j in 7:
    var worker=unit("villager",0,p+Vector2(-5+j%4*1.4,1+j/4*1.4))
    hold(worker)
  if s==1:
   g.zoom=20.
   for j in 12:
    var ar=unit("archer",0,p+Vector2(-5.-(j%2)*1.4,j/2*1.25-3.2))
    hold(ar)
    var b=unit("soldier" if j%3 else "cavalry",1,p+Vector2(10.+j%3,j/3*1.3-2.))
    charge(b,p-Vector2(5,0))
   target=m.u[4]
   put(target,p+Vector2(9,0))
   m.command(4,10,p-Vector2(5,0))
  if s==2:
   g.zoom=27.
   for j in 5:
    var b=unit("siege",0,p+Vector2(2,j*2.-4.))
    hold(b)
   for j in 9:
    var b=unit("cavalry",1,p+Vector2(15+j%3,j/3*2.-2.))
    charge(b,p)
   for j in 6: charge(unit("soldier",0,p+Vector2(4,j-3)),p+Vector2(13,0))
  if s==3:
   a.weapon=2
   for j in 19:
    var b=unit("soldier" if j%4 else "archer",1,p+Vector2(17+j%4,(j/4-2)*1.2))
    charge(b,p)
  if s==4:
   target=m.u[m.crowns[1].fort.gate]
   m.command(1,m.Cmd.BUY_GUN+1,p)
   a.weapon=1
  if s==5:
   for b in m.u.values():
    if b.k=="water" and b.p==p:
     target=m.Gear.chest_point(b)
     for id in b.guards: m.u[id].hp=0
   p=target+Vector2(0,7.)
   a.reserve[0]=12
   a.ammo[0]=4
   g.set_build(true)
   Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
   cursor.visible=true
  if s>=3: put(a,p)
  g.camera(DT)
  for f in 96:
   if s==0:
    select_box(f,p+Vector2(-6,-.5),p+Vector2(.5,3.5),target.p)
    if f>39: g.focus.x+=.044
   if s==1:
    select_box(f,p+Vector2(-7.6,-5),p+Vector2(-3.8,4.),target.p)
    if f>38: g.focus.x+=.045
   if s==2:
    select_box(f,p+Vector2(.5,-6),p+Vector2(3.3,5),p+Vector2(11,0))
    if f>33: g.focus.x+=.09
   if s>=3:
    var fire=false
    var move=Vector2.ZERO
    if s==3:
     g.yaw=-PI/2-.19*(1.-smoothstep(0.,17.,f))+.1*smoothstep(40.,86.,f)
     g.pitch=-.055-.12*smoothstep(21.,68.,f)
     if f==19: g.issue(m.Cmd.JUMP,p)
     fire=f in [16,17] or f>58
     if f>45: move=Vector2(.65,.55)
    if s==4:
     var d=target.p-a.p
     g.yaw=atan2(-d.x,-d.y)+.18*(1.-smoothstep(0.,29.,f))
     g.pitch=atan2(m.Garrison.deck(target)+1.67-1.62,d.length())-.17*(1.-smoothstep(0.,42.,f))
     if f==24 or f==74: g.issue(2,p)
     fire=f in [49,50]
     if f<22: move=Vector2(.7,.5)
     if f>74: move=Vector2(.6,-.8)
    if s==5:
     g.yaw=0.
     var btn=Shop.panel(g.hud).position+Shop.button(0,2).get_center()
     aim(btn,.29)
     if f==14:
      tap()
      Shop.click(g.hud,btn)
     if f==32:
      g.set_build(false)
      cursor.visible=false
     if f==58: g.issue(m.Cmd.RELOAD,p)
     g.pitch=-.19-.27*smoothstep(46.,79.,f)
     if f>=39 and f<63: move=Vector2.UP
    if f%3!=0:
     g.apply_controls(1,move,-Basis.from_euler(Vector3(g.pitch,g.yaw,0)).z,fire)
     var first=m.effects.size()
     m.tick(.05)
     g.queue_effects(first)
    g.acc=-1.
   await frame()
  print("done ",s," ",a.kills," ",a.get("caches",{})," ",a.get("tuning",[])," ",a.get("ammo",[]))
