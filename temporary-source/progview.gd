extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=2
 g.choose_lineage(2)
 g.start("solo",false)
 g.address.hide()
 var m=g.sim
 var a=m.u[g.me]
 a.p=Vector2(-28,1)
 a.goal=a.p
 g.hero_zoom=19.
 g.world.showcase(-1,0,0.,0)
 m.clock=1100.
 m.shrine.opens=1125.
 m.shrine.closes=1155.
 m.reward(a,580,1190)
 for slot in [0,1,2,0,1,3,3,1,0,1]: m.command(a.id,g.Cmd.TRAIN_SKILL+slot,a.p)
 m.command(a.id,g.Cmd.RELIC+1,a.p)
 m.command(a.id,g.Cmd.FORGE,a.p)
 m.command(a.id,g.Cmd.POWER,a.p)
 for open in [true,false]:
  g.build_open=open
  if not open:
   var foe=m.u[4]
   foe.p=a.p+Vector2(2,-3)
   m.reward(foe,0,1400)
   m.hurt(a,foe,99999.)
   g.play_effects()
  for j in 5:
   g.camera(.016)
   g.world.render(m,g.me,.006)
   m.effects.clear()
   g.hud.queue_redraw()
   await process_frame
   RenderingServer.force_draw(false)
  root.get_texture().get_image().save_png("res://.tmp/build-"+str(open)+".png")
 quit()
