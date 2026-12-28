extends SceneTree
var g
var shot=-1
var frame=0
var tick_count=0
var roles=[-1,3,0,1,2,3]
var lengths=[90,180,180,180,210,225]
func _initialize():
 setup.call_deferred()
func setup():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 next()
 process_frame.connect(step)
func next():
 shot+=1
 frame=0
 tick_count=0
 if shot>=roles.size():
  quit()
  return
 print("SHOT ",shot)
 if shot==0: return
 g.reset()
 g.pick=roles[shot]
 g.start("solo")
 Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
 var m=g.sim
 var skip=[0,0,56,0,0,6290][shot]
 m.humans.clear()
 for j in skip:
  m.tick(.05)
  m.effects.clear()
 if shot!=5: m.humans[g.me]=true
 else: g.mode="replay"
 g.focus=m.u[g.me].p
 g.world.fog_time=0
func cmd(i,p):
 g.sim.command(g.me,i,p)
 g.marker=.65
 g.last_target=p
func step():
 if shot>=roles.size(): return
 var m=g.sim
 var t=frame/30.
 g.elapsed+=1./30
 g.address.visible=shot==0
 g.marker-=1./30
 var move=Vector2.ZERO
 var fire=false
 match shot:
  0:
   if frame==50: g.pick=3
  1:
   g.focus=Vector2(-40+t*1.35,0)
   g.zoom=29+t*1.4
   if frame==21: cmd(26,Vector2(-42,-7))
   if frame==51: cmd(21,Vector2.ZERO)
   if frame==77: cmd(20,Vector2.ZERO)
   if frame==100: cmd(20,Vector2.ZERO)
   if frame==120: cmd(1,Vector2(-19,0))
   if frame==145: cmd(3,Vector2(-34,0))
  2:
   var target=m.u[4].p
   if frame==0: cmd(6,Vector2.ZERO)
   if frame==0: cmd(10,Vector2(12,-2))
   if frame==65: cmd(1,target)
   if frame==3: cmd(2,target)
   if frame==88: cmd(10,target)
   if frame==85: cmd(0,target)
   if frame==106: cmd(3,target)
  3:
   var a=m.u[1]
   var b=m.u[5]
   var v=b.p-a.p
   g.yaw=lerp_angle(g.yaw,atan2(-v.x,-v.y),.22)
   g.pitch=lerpf(g.pitch,atan2(.38,v.length()),.18)
   if frame<45: move=Vector2(1,0)
   elif frame>124: move=Vector2(1,0)
   if frame in [37,123]: cmd(2,b.p)
   fire=frame>37
   if frame==127: cmd(0,b.p)
  4:
   move=Vector2(1,0) if frame<94 else Vector2.ZERO
   g.yaw=-PI/2-.19*sin(t*.94)
   g.pitch=-.29-.08*sin(t*.91)
   if frame==62: cmd(2,Vector2(-18,6))
   if frame==113: cmd(3,Vector2(-3,0))
   if frame==158: cmd(1,Vector2(-6,1))
   if frame==187: cmd(0,m.u[2].p)
   fire=frame>86
  5:
   g.focus=Vector2(36+minf(t*1.8,8),0)
   g.zoom=30-minf(t*2,10)
 g.camera(1./30)
 if shot>0:
  while tick_count*3<2*(frame+1):
   if shot!=5: g.apply_controls(g.me,move,-g.world.cam.global_basis.z,fire)
   m.tick(.05)
   tick_count+=1
  for e in m.effects:
   var dist=g.focus.distance_to(e[0]) if shot==5 else m.u[g.me].p.distance_to(e[0])
   if dist<23: g.sound.cue(0 if e[3]==0 else (2 if e[2] in [Color.CYAN,Color.AQUAMARINE] else 1),-8-dist*.7)
  if frame%45==0: print(m.clock," ",m.u[g.me].hp," ",m.notices," ",m.winner)
  if shot==5 and frame==157: g.sound.cue(4)
 g.world.render(m,g.me,1./30)
 g.hud.queue_redraw()
 RenderingServer.force_draw(false,1.0/30.0)
 frame+=1
 if frame>=lengths[shot]: next.call_deferred()
