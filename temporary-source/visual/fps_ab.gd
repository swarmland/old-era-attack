extends SceneTree

# Repeatable first-person contact sheet, including equipment transitions
# and a third-person check of each lineage at the same time of day.
var path=""
var game
var result=0

func _initialize(): run.call_deferred()

func capture(key):
 await process_frame
 RenderingServer.force_draw(false)
 if root.get_texture().get_image().save_png(path+key+".png")!=OK:
  push_error("Cannot save "+key)
  result=1

func run():
 var args=OS.get_cmdline_user_args()
 var label=args[0] if args.size() else "shooter"
 if not label.is_valid_identifier():
  quit(1)
  return
 path="res://.tmp/visual/"+label+"/"
 if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))!=OK:
  quit(1)
  return
 RenderingServer.render_loop_enabled=false
 seed(17)
 game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.set_process_unhandled_input(false)
 game.pick=1
 game.start("solo",false)
 game.set_graphics(0 if "potato" in args else 3)
 game.graphics_notice=0.
 game.address.visible=false
 game.sound.muted=true
 var w=game.world
 w.showcase(-1,0,0.,0)
 var a=game.sim.u[1]
 a.p=Vector2(-20.,-.5)
 a.goal=a.p
 game.yaw=-PI/2
 game.pitch=-.085
 game.hud.visible=false
 game.sim.clock=10.
 DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
 var previous=load("res://.tmp/visual/old_arc.gd").new()
 w.cam.add_child(previous)
 var models=[previous,w.view_model]
 for i in 8:
  game.camera(.016)
  w.render(game.sim,1,.016)
 for quality in [3,0]:
  game.set_graphics(quality)
  previous.set_detail(quality)
  var costs=[[],[]]
  for round_id in 4:
   for id in ([0,1] if round_id%2==0 else [1,0]):
    models[id].visible=true
    models[1-id].visible=false
    for slot in 9:
     a.weapon=slot
     for i in 19:
      var stamp=Time.get_ticks_usec()
      a.shot_at=game.sim.clock-.016*i
      models[id].style(a,game.sim.clock,.016)
      RenderingServer.force_draw(true,.016)
      var elapsed=Time.get_ticks_usec()-stamp
      if i>=3 and round_id>0: costs[id].append(elapsed*.001)
      await process_frame
  for id in 2:
   var values=costs[id]
   values.sort()
   print("quality ",quality," ",["original","updated"][id]," n ",values.size()," median ",values[values.size()/2]," p95 ",values[ceili(.95*values.size())-1])
 game.queue_free()
 await process_frame
 quit()
