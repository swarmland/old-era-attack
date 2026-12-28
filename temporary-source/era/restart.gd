extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 RenderingServer.render_loop_enabled=false
 for i in 24:
  if i>0: g.reset()
  g.pick=0
  g.start("solo",false)
  g.sim.humans.clear()
  g.sim.Bots.draft(g.sim,i%g.sim.Bots.LINEUPS.size())
  g.world.showcase(-1,0,0.,0)
  for j in 60:
   g._process(1./60.)
   await process_frame
   RenderingServer.force_draw(true,1./60.)
  print("Round ",i," cache ",g.world.champion_scenes.size()," MB ",Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.," nodes ",get_node_count()," orphan ",Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
 RenderingServer.render_loop_enabled=true
 g.queue_free()
 await process_frame
 await process_frame
 quit()
