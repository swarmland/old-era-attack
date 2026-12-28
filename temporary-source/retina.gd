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
 g.hero_distance=23.
 g.hero_zoom=23.
 print(root.size)
 for i in 90:
  var p=Vector2(-142+(i%30)*.5,93-(i%30)*.24)
  if i==30: w.apply_budget(1)
  if i==60: g.set_graphics(0)
  a.p=p
  a.face=2.
  g.camera(.016)
  w.render(m,0,.016)
  await process_frame
  RenderingServer.force_draw(false)
  var img=root.get_texture().get_image()
  if i==14: img.save_png("res://.tmp/retina.png")
  img.resize(480,300)
  img.save_png("res://.tmp/"+key+str(i)+".png")
 quit()
