extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 RenderingServer.render_loop_enabled=false
 for role in [0,2]:
  g.reset()
  g.pick=role
  g.start("solo",false)
  var a=g.sim.u[g.me]
  for quality in [0,3]:
   g.set_graphics(quality)
   g.graphics_notice=0
   for j in 40:
    var p=g.sim.Fort.point(0,85.-1.6*j,5.*sin(j*.3))
    if j>=20: p=Vector2(-44.+(j-20)*2.4,10.*sin(j*.25))
    a.p=p
    a.goal=p
    g.hero_zoom=16.+7.*sin(j*.24)
    g.camera(.05)
    g.world.showcase(-1,0,0.,0)
    g.world.render(g.sim,g.me,.05)
    g.hud.queue_redraw()
    await process_frame
    RenderingServer.force_draw(false,.05)
    var img=root.get_texture().get_image()
    img.resize(160,100)
    var bright=0
    for y in range(12,84):
     for x in range(29,130):
      var c=img.get_pixel(x,y)
      if minf(c.r,minf(c.g,c.b))>.66: bright+=1
    if bright>360: print("CHECK ",role," ",quality," ",j," ",bright)
    img.save_png("res://.tmp/qa2/s%d%d-%02d.png"%[role,quality,j])
   print("SWEEP ",role," ",quality," done")
 g.queue_free()
 await process_frame
 quit()
