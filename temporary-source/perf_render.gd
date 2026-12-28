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
 await shot("perf-menu")
 g.pick=3
 g.start("solo")
 g.zoom=45
 g.focus=Vector2(-23,-2)
 g.issue(12,Vector2(-35,-15))
 await shot("perf-west")
 g.set_map(true)
 var hover=InputEventMouseMotion.new()
 hover.position=root.get_final_transform()*g.hud.atlas.project(Vector2(-35,-15))
 hover.global_position=hover.position
 Input.parse_input_event(hover)
 Input.flush_buffered_events()
 await shot("perf-atlas")
 g.set_map(false)
 g.zoom=39
 g.focus=Vector2.ZERO
 await shot("perf-king")
 g.reset()
 g.pick=2
 g.start("solo")
 g.sim.u[2].p=Vector2(-6,.5)
 g.pitch=-.32
 await shot("perf-quality")
 g.toggle_graphics()
 await shot("perf-fast")
 g.toggle_graphics()
 g.reset()
 g.pick=0
 g.start("solo")
 g.sim.u[0].p=Vector2(1,9)
 g.focus=g.sim.u[0].p
 await shot("perf-ford")
 g.sim.u[0].p=Vector2(-1,0)
 g.focus=Vector2.ZERO
 g.sim.windup(g.sim.u[6],Vector2.ZERO,2.6,10.,2.)
 await shot("perf-warning")
 g.reset()
 g.pick=1
 g.start("solo")
 g.sim.u[1].p=Vector2(-7,1.)
 g.pitch=-.12
 await shot("perf-bank")
 g.reset()
 g.pick=2
 g.start("solo")
 g.sim.u[2].p=Vector2(-6.,-6.)
 g.pitch=-.28
 g.yaw=-1.02
 await shot("perf-river")
 g.queue_free()
 await create_timer(.6).timeout
 quit()
