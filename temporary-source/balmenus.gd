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
 for entry in [[0,0,"warrior-races"],[0,3,"reaver"],[1,1,"shooter-races"],[2,1,"archon"],[2,2,"geomancer"],[2,3,"stormbinder"],[3,1,"king-races"]]:
  g.pick=entry[0]
  g.warrior_race=entry[1]
  g.wizard_race=entry[1]
  g.shooter_race=entry[1]
  g.race=entry[1]
  g.side=1 if entry[1]==2 else 0
  await shot("new-"+entry[2])
 g.pick=1
 g.shooter_race=1
 g.start("solo")
 g.pitch=0.
 await shot("new-windrunner")
 g.queue_free()
 await create_timer(.6).timeout
 quit()
