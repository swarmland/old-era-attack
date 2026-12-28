extends SceneTree
const FPS=preload("res://shooter.gd")
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=1
 g.side=0
 g.choose_lineage(0)
 g.start("solo",false)
 g.address.visible=false
 g.set_graphics(2)
 g.graphics_notice=0.
 g.world.showcase(-1,0,0,1)
 g.hud.atlas.game=g
 g.hud.atlas.layout()
 var m=g.sim
 var a=m.u[g.me]
 a.p=Vector2(-39,-1)
 a.goal=a.p
 RenderingServer.render_loop_enabled=false
 for frame in 420:
  var t=frame/30.
  g.yaw=-PI/2.+.17*sin(t*1.05)-.22*cos(t*.51)
  g.pitch=-.07-.045*cos(t*1.64)
  g.elapsed=t
  if frame==76: FPS.reload_cell(a)
  if frame==120: FPS.equip(a,1)
  if frame==201: FPS.equip(a,2)
  if frame==263: FPS.equip(a,3)
  if frame==326: FPS.equip(a,0)
  a.scope=frame>=45 and frame<72
  a.aim=-Basis.from_euler(Vector3(g.pitch,g.yaw,0)).z
  a.stamp=m.clock
  a.move=Vector2(.72,.0) if frame<46 or frame>=340 else Vector2.ZERO
  a.fire=frame>=26 and frame<69 or frame>=165 and frame<170 or frame>=356 and frame<391
  m.tick(1./30.)
  g.camera(1./30.)
  g.play_effects()
  g.world.render(m,g.me,1./30.)
  g.hud.queue_redraw()
  await process_frame
  RenderingServer.force_draw(false,1./30.)
 print("DONE")
 quit()
