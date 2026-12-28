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
 while not FileAccess.file_exists("res://.tmp/long.bin"): await process_frame
 var snapshot=FileAccess.open("res://.tmp/long.bin",FileAccess.READ).get_var()
 m.u=snapshot[0]
 m.crowns=snapshot[1]
 m.raid=snapshot[2]
 m.shrine=snapshot[3]
 var a=m.u[0]
 a.hp=5750
 a.level=10
 a.lineage=0
 var key=OS.get_cmdline_user_args()[0]
 var w=g.world
 g.set_graphics(3)
 for b in m.u.values():
  if b.p.distance_to(Vector2(-134,90))<30: print(b.k,b.p)
 g.hero_distance=23.
 g.hero_zoom=23.
 print(root.size)
 for i in 150:
  var p=Vector2(-146+(i%50)*.38,96.-(i%50)*.19)
  if i==50: w.apply_budget(1)
  if i==100: g.set_graphics(0)
  a.p=p
  a.face=2.1+.5*sin(i*.5)
  m.clock+=.05
  m.effects.clear()
  g.camera(.05)
  w.render(m,0,.05)
  await process_frame
  RenderingServer.force_draw(false)
  var img=root.get_texture().get_image()

  img.resize(480,300)
  img.save_png("res://.tmp/"+key+str(i)+".png")
 quit()
