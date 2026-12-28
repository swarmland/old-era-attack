extends SceneTree
var g
var result=0

func save_frame(key):
 if root.get_texture().get_image().save_png("res://.tmp/ui/"+key+".png")!=OK:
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
 m.humans.erase(3)
 for i in 3300:
  m.tick(.05)
  m.effects.clear()
  if i>2400 and m.u.values().any(func(b): return b.t==0 and b.get("cargo",0)>0): break
 m.humans[3]=true
 for key in ["king","map","water","risk","wizard"]:
  if key=="map": g.set_map(true)
  if key=="water": g.toggle_water()
  if key=="risk":
   g.set_map(false)
   m.crowns[0].town.food=2
  if key=="wizard":
   g.me=2
   g.pitch=-.28
   g.yaw=-PI/2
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
