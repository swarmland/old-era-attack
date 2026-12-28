extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=0
 g.start("solo",false)
 g.world.showcase(-1,0,0.,0)
 RenderingServer.render_loop_enabled=false
 var maps=g.world.character_maps
 for tier in [0,3,0,2,0,3]:
  var start=Time.get_ticks_msec()
  g.set_graphics(tier)
  var switch_ms=Time.get_ticks_msec()-start
  var n=0
  while true:
   g.camera(.016)
   g.world.render(g.sim,g.me,.016)
   await process_frame
   RenderingServer.force_draw(true,1./60.)
   n+=1
   if n>3000: quit(1); return
   if maps.task<0 and maps.pending.is_empty() and n>10: break
  var errors=0
  for item in maps.entries:
   if item.texture.get_width()!=maps.target(item) or not item.texture.get_image().has_mipmaps():
    print("Bad ",item.path," ",item.offset," ",item.texture.get_size()," target ",maps.target(item)," mips ",item.texture.get_image().has_mipmaps())
    errors+=1
  print("Quality ",tier," textures ",maps.entries.size()," errors ",errors," switch ms ",switch_ms," total ms ",Time.get_ticks_msec()-start," frames ",n," MB ",Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.)
  if errors or maps.entries.size()<30: quit(1); return
 RenderingServer.render_loop_enabled=true
 g.queue_free()
 await process_frame
 quit()
