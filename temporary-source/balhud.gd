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
 g.warrior_race=3
 await shot("balancepick")
 g.start("solo")
 var a=g.sim.u[0]
 var b=g.sim.u[4]
 a.p=Vector2(-11,0)
 a.goal=a.p
 g.focus=a.p
 b.p=a.p+Vector2(5,-2)
 g.sim.humans[4]=true
 b.goal=b.p
 b.streak=4
 g.sim.reward(a,90,100)
 g.issue(5,a.p)
 await shot("balancehud")
 g.queue_free()
 await create_timer(.6).timeout
 quit()
