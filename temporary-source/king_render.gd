extends SceneTree
var g
func _initialize(): play.call_deferred()
func shot(k):
 for j in 6:
  await process_frame
  RenderingServer.force_draw(false)
 var img=root.get_texture().get_image()
 img.save_png("res://.tmp/"+k+".png")
func play():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.pick=3
 for i in 3:
  g.race=i
  await shot("choose"+str(i))
  g.start("solo")
  g.issue(26,Vector2(-42,-7))
  g.issue(21 if i!=1 else 22)
  g.army=2 if i==1 else 1
  g.issue(34+g.army,Vector2(-33,6))
  g.issue(3,Vector2(-38,2))
  await shot("king"+str(i))
  g.reset()
 quit()
