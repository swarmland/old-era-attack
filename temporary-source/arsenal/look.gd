extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=1
 g.start("solo",false)
 g.set_graphics(3)
 var m=g.sim
 var a=m.u[1]
 a.p=Vector2(-8,0)
 g.yaw=-PI*.5
 g.pitch=-.115
 g.world.showcase(-1,0,0.,1)
 var key=OS.get_cmdline_user_args()[0]
 for index in 5:
  m.command(1,g.Cmd.EQUIP+mini(3,index),a.p)
  if index==4:
   m.command(1,g.Cmd.EQUIP,a.p)
   a.ammo[0]=4
   a.loading=.58
  a.drawing=0.
  for j in 5:
   g.camera(.033)
   g.world.render(m,1,.033)
   g.hud.queue_redraw()
   await process_frame
   RenderingServer.force_draw(false)
  root.get_texture().get_image().save_png("res://.tmp/arsenal/"+key+str(index)+".png")
 g.queue_free()
 await process_frame
 quit()
