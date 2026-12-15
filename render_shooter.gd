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
 for slot in 9:
  a.owned|=1<<slot
  game.sim.Gear.fill(a,slot)
 for i in 9:
  a.weapon=i
  for j in 6:
   game.camera(.016)
   w.render(game.sim,1,.016)
  await capture("slot%d"%i)
 a.weapon=0
 a.shot_at=9.98
 game.hud.visible=true
 w.render(game.sim,1,.016)
 await capture("burst")
 game.hud.visible=false
 for stage in ["recover","settled"]:
  game.sim.clock+=.14
  w.render(game.sim,1,.016)
  await capture(stage)
 a.shot_at=0.
 a.loading=game.FPS.RELOAD_TIME[0]*.5
 for j in 16: w.render(game.sim,1,.016)
 await capture("turn")
 a.loading=0.
 a.move=Vector2.UP
 a.stance=game.FPS.RUN
 for j in 24: w.render(game.sim,1,.016)
 await capture("sprint")
 a.move=Vector2.ZERO
 a.stance=0
 a.scope=true
 for j in 24:
  game.camera(.016)
  w.render(game.sim,1,.016)
 await capture("focus")
 a.scope=false
 for i in 3:
  a.lineage=i
  a.p=Vector2(-317.,211.5)
  a.goal=a.p
  game.yaw=-1.068
  game.pitch=-.15
  for j in 24:
   game.camera(.016)
   w.render(game.sim,1,.016)
  await capture("bridge%d"%i)
  w.view_model.visible=false
  var model=w.Gait.new()
  w.add_child(model)
  model.assemble(w,"shooter"+str(i*2),0)
  model.position=w.pos(a.p)
  model.pose(a,Vector3.ZERO,.016,null)
  w.cam.fov=35
  var focus=model.position+Vector3.UP*1.23
  w.cam.position=focus+Vector3(1.86,.07,2.42)
  w.cam.look_at(focus)
  await capture("lineage%d"%i)
  if i==0:
   a.shot_at=game.sim.clock
   model.pose(a,Vector3.ZERO,.016,null,game.sim.clock+.03)
   await capture("shoulder")
   a.loading=game.FPS.RELOAD_TIME[0]*.5
   model.pose(a,Vector3.ZERO,.016,null,game.sim.clock+.55)
   await capture("support")
   a.loading=0.
   a.shot_at=-10.
  for slot in [1,2,4,5,7,8]:
   a.weapon=slot
   model.pose(a,Vector3.ZERO,.016,null)
   if i==0: await capture("carry%d"%slot)
  a.weapon=0
  model.queue_free()
 game.queue_free()
 await process_frame
 quit(result)
