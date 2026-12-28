extends SceneTree
var g
var result=0

func save_frame(key):
 if root.get_texture().get_image().save_png("res://.tmp/review/"+key+".png")!=OK:
  push_error("Failed to save "+key)
  result=1

func _initialize(): play.call_deferred()
func play():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g._process(.016)
 g.pick=3
 g.start("solo",false)
 g.world.showcase(-1,0,0.,0)
 g.focus=Vector2(-72.,12.)
 g.zoom=23.
 var m=g.sim
 for i in 4800:
  m.tick(.05)
  m.effects.clear()
  if i>620 and m.u[13].cargo>0 and m.u[13].p.x< -73.8: break
 for key in ["farm","harvest","famine"]:
  if key=="harvest":
   g.focus=Vector2(-70.,15.)
   g.zoom=16.
   g.hud.visible=false
  if key=="famine":
   g.hud.visible=true
   m.crowns[0].town.food=0
  for j in 14:
   g.camera(.016)
   g.world.render(m,g.me,.016)
   g.hud.queue_redraw()
   await process_frame
   RenderingServer.force_draw(false)
  save_frame(key)
 g.queue_free()
 await create_timer(.2).timeout
 quit(result)
