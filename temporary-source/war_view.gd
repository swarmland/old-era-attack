extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.pick=0
 g.choose_lineage(0)
 g.start("solo",false)
 var m=g.sim
 var a=m.u[g.me]
 a.p=Vector2.ZERO
 a.goal=a.p
 g.hero_zoom=10.
 g.world.showcase(-1,0,0.,0)
 for k in ["barrier","spin","shade","path"]:
  m.Warrior.reset(a)
  a.cd=[0.,0.,0.,0.]
  a.lineage=0 if k in ["barrier","spin"] else 1
  var q=Vector2(-4,-6)
  if k=="path": g.stroke=PackedVector2Array([q,Vector2(3,-4),Vector2(2,1)])
  else: m.command(a.id,2 if k=="barrier" else 3,q)
  m.clock+=.5
  for j in 12:
   g.camera(.016)
   g.world.render(m,g.me,.016)
   g.hud.queue_redraw()
   await process_frame
   RenderingServer.force_draw(false)
  root.get_texture().get_image().save_png("res://.tmp/war-"+k+".png")
 quit()
