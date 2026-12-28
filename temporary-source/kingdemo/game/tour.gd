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
 for s in 4:
  start(3)
  p=[Vector2(-326,216),Vector2(-438,15),Vector2(-373,-332),Vector2(-144,42)][s]
  var dir=Vector2(60,-33).normalized()
  var ids=PackedInt32Array()
  g.zoom=[32.,24.,32.,18.][s]
  g.focus=p
  if s==0:
   for j in 16:
    var b=unit("cavalry" if j<8 else "soldier",0,p-dir*(j/4*1.8)+dir.orthogonal()*(j%4*1.45-2.1))
    charge(b,p+dir*52.)
    ids.append(b.id)
  else:
   for b in m.u.values():
    if b.k=="water" and b.p==p:
     target=b
     if s!=2:
      for id in b.guards: m.u[id].hp=0
   if s==1:
    unit("settlement",0,p-Vector2(6,3))
    for j in 3:
     var q=p+Vector2(-6+j*5,5)
     var site=unit("foundation",0,q)
     site.r=m.STATS["farm"][5]
     site.merge({blueprint="farm",progress=.78-.16*j,duration=6.})
     var v=unit("villager",0,q+Vector2(0,-2.2))
     m.RTS.assign(m,a,v,m.RTS.BUILD,q,site.id)
     ids.append(v.id)
   if s==2:
    for j in 9:
     var b=unit("archer" if j>4 else "cavalry",0,p+Vector2(-11-j%3,j-4))
     charge(b,p+Vector2(6,0))
     ids.append(b.id)
   if s==3:
    for j in 2:
     var v=unit("villager",0,p+Vector2(-9,j*2-1))
     hold(v)
     ids.append(v.id)
    g.focus=p+Vector2(-4,0)
  g.squad_ui.select(g,ids,false)
  g.camera(DT)
  for f in [122,140,123,225][s]:
   if s==0:
    g.focus=p+dir*(f*.202)
    aim(screen(g.focus+dir*6.))
   if s==1:
    aim(screen(p+Vector2(-6+10*smoothstep(15.,126.,f),5)))
    g.focus=p+Vector2(-4+5*smoothstep(10.,128.,f),2)
   if s==2:
    g.focus=p+Vector2(-7+11*smoothstep(0.,122.,f),0)
    aim(screen(p))
   if s==3:
    aim(screen(p))
    if f==27:
     tap()
     g.squad_ui.context(g,p)
    g.focus=p+Vector2(-4+5*smoothstep(25.,111.,f),0)
    if f%20==0: print("cap ",f," ",m.Pop.capacity(m,0)," ",target.owner)
   await frame()
  print("done ",s)
