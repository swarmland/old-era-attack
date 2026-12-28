extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 for i in [3,0,1,2]:
  g.reset()
  g.pick=i
  g.start("solo")
  for j in 5: await process_frame
  await shot(str(i))
  var k=InputEventKey.new()
  k.keycode=KEY_F1
  k.pressed=true
  g._unhandled_input(k)
  g.hud.get_viewport().warp_mouse(g.hud.production_row(6).get_center() if i==3 else g.hud.skill_box(0).get_center())
  for j in 4: await process_frame
  print("tip ",g.hud.tip_title)
  await shot(str(i)+"tip")
  k.pressed=false
  g._unhandled_input(k)
  if i==2:
   g.hud.compact=true
   for j in 4: await process_frame
   await shot("compact")
 quit()
func shot(n):
 await RenderingServer.frame_post_draw
 var img=root.get_texture().get_image()
 img.resize(1080,675)
 img.save_png("res://.tmp/symbols/"+n+".png")
