extends SceneTree
func _initialize(): play.call_deferred()
func play():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.pick=0
 g.choose_lineage(0)
 g.start("solo",false)
 g.address.hide()
 g.hud.hide()
 g.world.showcase(-1,0,0.,0)
 var m=g.sim
 m.clock=835.
 var a=m.u[0]
 var key=OS.get_cmdline_user_args()[0]
 var w=g.world
 g.set_graphics(3)
 for b in m.u.values():
  if b.p.distance_to(Vector2(-134,90))<30: print(b.k,b.p)
 for i in 72:
  var p=Vector2(-148+i*.4,97-i*.2)
  a.p=p
  a.face=2.
  g.camera(.016)
  w.render(m,0,.016)
  await process_frame
  RenderingServer.force_draw(false)
  var img=root.get_texture().get_image()
  img.resize(480,300)
  img.save_png("res://.tmp/"+key+str(i)+".png")
 quit()
