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
 g.pick=0
 for i in 4:
  g.warrior_race=i
  await shot("warpick"+str(i))
  g.start("solo")
  var a=g.sim.u[0]
  var b=g.sim.u[4]
  a.p=Vector2(-11,0)
  a.goal=a.p
  g.focus=a.p
  b.p=a.p+Vector2(2,0)
  g.sim.humans[4]=true
  b.goal=b.p
  g.issue(10,b.p)
  g.issue(2,a.p)
  await create_timer(1.64).timeout
  g.issue(3,b.p)
  await shot("warfight"+str(i))
  g.reset()
 g.queue_free()
 await create_timer(.6).timeout
 quit()
