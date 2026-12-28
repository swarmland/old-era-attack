extends SceneTree
const D="res://.tmp/pov/"
const Reader=preload("res://.tmp/pov/reader.gd")
var g
var role
var f=0
var anchor=3
var last=-1
var heading=PI*.5
func _initialize(): run.call_deferred()
func ruler(m):
 var section=int(m.clock/25.)%6
 var idx=int(m.clock/25.)
 if idx!=last:
  last=idx
  anchor=4*g.side+[3,0,2,3,1,0][section]
  if section in [1,2,5]:
   var furthest=-1.
   for b in m.u.values():
    if b.t!=g.side or b.hp<=0: continue
    if b.k!=["","villager","soldier","","","siege"][section]: continue
    var score=b.p.distance_to(m.u[g.me].p)
    if score>furthest:
     furthest=score
     anchor=b.id
 var unit=m.u.get(anchor)
 if not unit or unit.hp<=0: unit=m.u[g.me]
 var goal=unit.p
 if unit.id==g.me: goal+=Vector2(9*(1-2*g.side),0)
 g.focus=goal if g.focus.distance_to(goal)>25. else g.focus.lerp(goal,.32)
 g.zoom=52. if unit.id==g.me else 44.
 g.hud.atlas.expanded=f%750>=700 and m.winner<0
 g.hud.atlas.layout()
func run():
 var args=OS.get_cmdline_user_args()
 role=int(args[0])%4
 var limit=int(args[1])
 var step=int(args[2])
 var dt=step*.1
 var file=FileAccess.open(D+"game.bin",FileAccess.READ)
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=role
 g.side=1-int(args[0])/4
 g.me=role+4*g.side
 g.mode="solo"
 g.address.visible=false
 g.set_graphics(int(args[3]))
 g.graphics_notice=0.
 g.world.showcase(-1,0,0,role)
 g.hud.atlas.game=g
 g.hud.atlas.layout()
 g.focus=g.sim.u[g.me].p
 heading=PI*.5*(1-2*g.side)
 g.pitch=-.085 if role==1 else -.31
 var first=int(args[4])
 for skip in first:
  var length=file.get_32()
  file.seek(file.get_position()+length)
 f=first
 RenderingServer.render_loop_enabled=false
 var start=Time.get_ticks_msec()
 var m=g.sim
 var end_frames=0
 while true:
  if m.winner==-1:
   if file.get_position()>=file.get_length():
    push_error("Replay ended early at "+str(f))
    break
   var packet=file.get_var()
   if not Reader.install(m,g.me,f,packet):
    push_error("Bad state "+str(f))
    break
   if f%step and m.winner==-1:
    f+=1
    continue
  else: end_frames+=1
  var hero=m.u[g.me]
  g.elapsed=m.clock
  if role==3: ruler(m)
  elif role==0: g.focus=hero.p
  else:
   var desired=hero.face
   if f==first: heading=desired
   elif hero.hp>0: heading=lerp_angle(heading,desired,1.-exp(-dt*8.))
   g.yaw=heading-PI
  g.camera(dt)
  g.play_effects()
  g.preview_spell()
  g.world.render(m,g.me,dt)
  g.hud.queue_redraw()
  if f%250==0 or m.winner>=0 and end_frames==0:
   print("VIEW ",role," frame ",f," sim ",m.clock," elapsed ",(Time.get_ticks_msec()-start)*.001," winner ",m.winner)
  RenderingServer.force_draw(false,dt)
  await process_frame
  f+=1
  if f>=limit or end_frames*dt>=4.: break
 print("DONE ",role," ",f," elapsed ",(Time.get_ticks_msec()-start)*.001)
 quit()
