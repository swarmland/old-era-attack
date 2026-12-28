extends SceneTree
const Reader=preload("res://.tmp/pov/reader.gd")
func _initialize(): run.call_deferred()
func run():
 var dir="res://.tmp/heroview/"+OS.get_cmdline_user_args()[0]
 var file=FileAccess.open("res://.tmp/pov/game.bin",FileAccess.READ)
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=1
 g.side=1
 g.me=5
 g.mode="solo"
 g.address.visible=false
 g.set_graphics(0 if dir.ends_with("low") else 2)
 g.graphics_notice=0.
 g.world.showcase(-1,0,0,1)
 g.hud.atlas.game=g
 g.hud.atlas.layout()
 g.pitch=-.085
 RenderingServer.render_loop_enabled=false
 var m=g.sim
 for f in 22181:
  if f not in [0,440,8500,22000,22180]:
   var n=file.get_32()
   file.seek(file.get_position()+n)
   continue
  if not Reader.install(m,5,f,file.get_var()):quit(1);return
  for slot in [4,6,7]:
   g.me=slot
   g.pick=slot%4
   var a=m.u[g.me]
   g.yaw=a.face-PI
   g.pitch=-.31
   g.focus=a.p
   g.elapsed=m.clock
   for j in 6:
    g.camera(.033)
    g.preview_spell()
    g.world.render(m,g.me,.033)
    g.hud.queue_redraw()
    await process_frame
    RenderingServer.force_draw(false,.033)
   root.get_texture().get_image().save_png(dir+str(f)+"-"+str(slot)+".png")
 print("FINISHED")
 quit()
