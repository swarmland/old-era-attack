extends SceneTree
var g
func _initialize(): run.call_deferred()
func shot(name):
 for i in 4:
  await process_frame
  RenderingServer.force_draw(false)
 root.get_texture().get_image().save_png("res://.tmp/ui-"+name+".png")
func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 await shot("warrior")
 g.pick=1
 g.shooter_race=1
 g.hud.lobby_mode=2
 await shot("join")
 g.pick=3
 g.race=2
 g.hud.lobby_mode=1
 await shot("king")
 g.pick=2
 g.side=1
 g.wizard_race=3
 g.hud.lobby_mode=0
 await shot("mage")
 g.start("solo")
 await shot("game")
 var esc=InputEventKey.new()
 esc.keycode=KEY_ESCAPE
 esc.pressed=true
 g._unhandled_input(esc)
 await shot("pause")
 g.confirm_leave=true
 await shot("confirm")
 g.sim.winner=g.side
 await shot("win")
 g.queue_free()
 await create_timer(.3).timeout
 quit()
