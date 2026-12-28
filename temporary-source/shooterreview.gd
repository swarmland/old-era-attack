extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=1
 g.choose_lineage(0)
 g.start("solo",false)
 g.address.hide()
 var m=g.sim
 var a=m.u[1]
 a.p=Vector2(-28,1)
 a.goal=a.p
 g.world.showcase(-1,0,0.,0)
 g.yaw=-PI*.5
 g.pitch=-.07
 a.aim=Vector3.RIGHT
 a.gold=1020
 for i in [1,3,5,6]: m.command(1,g.Cmd.BUY_GUN+i,a.p)
 m.command(1,g.Cmd.TUNE+5,a.p)
 m.command(1,g.Cmd.SWIFT_ARMOR,a.p)
 var enemy=m.u[5]
 enemy.p=a.p+Vector2(7,-1)
 enemy.prone=true
 enemy.crawl=1.
 enemy.face=-PI*.5
 for i in [-1,4,6,9,10,11]:
  g.build_open=i==-1
  if i>=0 and i<9:
   a.weapon=i
   a.drawing=0.
  if i==9: g.set_eagle(true)
  if i==10:
   g.set_eagle(false)
   a.weapon=6
   g.FPS.throw_orb(m,a,false)
   m.clock=.45
  if i==11:
   m.clock=2.
   m.resolve_strikes()
   m.clock=3.
  for j in 5:
   g.camera(.016)
   g.world.render(m,1,.05)
   g.hud.queue_redraw()
   await process_frame
   RenderingServer.force_draw(false)
  var n=g.world.models[5]
  print("Pose ",n.head.global_position-n.global_position)
  root.get_texture().get_image().save_png("res://.tmp/shooterreview"+str(i)+".png")
 quit()
