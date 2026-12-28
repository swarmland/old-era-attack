extends SceneTree
func _initialize(): play.call_deferred()
func play():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.pick=0
 g.start("solo")
 var m=g.sim
 var a=m.u[0]
 var site=m.Vale.closest(m,Vector2(-21,18))
 var boss=m.u[site.guards[0]]
 a.p=boss.p+Vector2(1.45,1.4)
 a.goal=a.p
 g.zoom=16
 g.focus=boss.p
 m.tick(.05)
 m.clock=.61
 Engine.time_scale=.001
 for j in 12:
  await process_frame
  RenderingServer.force_draw(false)
 root.get_texture().get_image().save_png("res://.tmp/npc-quake.png")
 g.me=2
 g.pick=2
 g.yaw=0
 m.u[2].p=boss.p+Vector2(-2.8,5.5)
 g.pitch=-.29
 for j in 6:
  await process_frame
  RenderingServer.force_draw(false)
 root.get_texture().get_image().save_png("res://.tmp/npc-mage.png")
 Engine.time_scale=1
 g.queue_free()
 await create_timer(.25).timeout
 quit()
