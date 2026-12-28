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
 g.pick=2
 g.side=1
 for i in 4:
  g.side=1 if i==2 else 0
  g.wizard_race=i
  await shot("wizpick"+str(i))
  g.start("solo")
  g.pitch=-.27
  g.yaw=-PI/2
  var a=g.sim.u[g.me]
  a.p=Vector2(-24,0)
  var tree=g.sim.spawn("tree",2,Vector2(-18,-3))
  g.issue(2,tree.p if i!=2 else Vector2(-18,3))
  var mouse=InputEventMouseButton.new()
  mouse.button_index=MOUSE_BUTTON_RIGHT
  mouse.pressed=true
  Input.parse_input_event(mouse)
  await shot("wizpreview"+str(i))
  mouse.pressed=false
  Input.parse_input_event(mouse)
  g.issue(3,g.aim_point())
  await create_timer(.68).timeout
  await shot("wizplay"+str(i))
  g.reset()
 g.queue_free()
 await create_timer(.6).timeout
 quit()
