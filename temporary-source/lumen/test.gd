extends SceneTree
const Reader=preload("res://.tmp/pov/reader.gd")
func _initialize(): run.call_deferred()
func run():
 var dir="res://.tmp/lumen/"+OS.get_cmdline_user_args()[0]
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
 for f in 30001:
  if f not in [440,2380,22000,26240,30000]:
   var n=file.get_32()
   file.seek(file.get_position()+n)
   continue
  if f==30000:
   g.me=1
   g.side=0
  if not Reader.install(m,g.me,f,file.get_var()):quit(1);return
  var a=m.u[g.me]
  g.yaw=a.face-PI
  g.elapsed=m.clock
  for slot in (range(7) if f==2380 else [0]):
   a.weapon=slot if slot<4 else 0
   a.scope=slot==4
   a.shot_at=m.clock-.025 if slot==5 else -1.
   a.loading=.6 if slot==6 else 0.
   for j in 7:
    g.camera(.05)
    g.world.render(m,g.me,.05)
    g.hud.queue_redraw()
    await process_frame
    RenderingServer.force_draw(false,.05)
   root.get_texture().get_image().save_png(dir+str(f)+"-"+str(slot)+".png")
 print("FINISHED")
 quit()
