extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=1
 g.start("solo",false)
 g.hud.visible=false
 var m=g.sim
 var d=m.Dragon.DEN
 m.u[1].p=d+Vector2.DOWN*10.
 m.clock=m.Dragon.WAKE
 m.Dragon.update(m)
 var boss=m.u[m.raid.id]
 var w=g.world
 w.showcase(-1,0,0.,1)
 var out="res://.tmp/alpine-dragon/unfurl/"
 DirAccess.make_dir_recursive_absolute(out)
 g.set_graphics(3)
 var at=w.pos(d)
 w.cam.fov=43.
 w.cam.position=at+Vector3(10,2.65,9)
 w.cam.look_at(at+Vector3(0,2.65,.4))
 for j in 50:
  m.clock=m.Dragon.WAKE+j/30.
  m.raid.fight=j>=10
  boss.wait=maxf(0.,1.71-(j-10)/30.)
  w.render(m,1,1./30.)
  w.view_model.visible=false
  await process_frame
  RenderingServer.force_draw(false)
  if j in [9,11,14,19,26,49]:
   root.get_texture().get_image().save_png(out+str(j)+".png")
 g.queue_free()
 await process_frame
 quit()
