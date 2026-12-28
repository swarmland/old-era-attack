extends SceneTree
func _initialize():
 capture.call_deferred()
func capture():
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.tmp"))
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 for i in [-1,0,1,2,3]:
  if i>=0:
   g.reset()
   g.pick=i
   g.start("solo")
  for j in 5: await process_frame
  await RenderingServer.frame_post_draw
  var img=root.get_texture().get_image()
  if i==-1: img.save_png("res://.tmp/menu.png")
  img.resize(864,540)
  img.save_png("res://.tmp/view%d.png"%i)
 quit()
