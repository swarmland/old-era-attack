extends SceneTree
var g
var result=0

func save_frame(key):
 if root.get_texture().get_image().save_png("res://.tmp/rally/"+key+".png")!=OK:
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
 m.command(3,12,Vector2(-23,33))
 g.focus=Vector2(-28,32)
 for i in 165:
  m.tick(.05)
  m.effects.clear()
 for key in ["king","map","water","sent","shooter","turn"]:
  if key=="map": g.set_map(true)
  if key=="water": g.toggle_water()
  if key=="sent":
   g.set_map(false)
   for i in 150:
    m.tick(.05)
    m.effects.clear()
  if key=="turn": g.yaw=2.4
  if key=="shooter":
   g.set_map(false)
   g.me=1
   m.u[1].p=Vector2(-24,48)
   g.pitch=-.12
   g.yaw=0.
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
