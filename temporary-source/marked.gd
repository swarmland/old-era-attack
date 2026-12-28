extends SceneTree
var g
func _initialize(): play.call_deferred()
func shot(k):
 for j in 5:
  await process_frame
  RenderingServer.force_draw(false)
 var img=root.get_texture().get_image()
 img.save_png("res://.tmp/"+k+".png")
func play():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.pick=1
 for i in 3:
  g.shooter_race=i
  if i==1: await shot("shootselect")
  g.start("solo")
  g.pitch=0.
  await shot("shooter"+str(i))
  g.issue(3,Vector2.ZERO)
  if i==2: g.sim.u[1].mark_end=4.
  await shot("special"+str(i))
  g.reset()
 g.queue_free()
 await create_timer(0.6).timeout
 quit()
