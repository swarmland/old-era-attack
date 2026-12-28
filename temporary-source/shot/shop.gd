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
 game.set_build(true)
 for scene in ["opening","preview","upgrade","smoke","full"]:
  if scene=="preview": game.hud.armory_slot=1
  if scene=="upgrade":
   a.gold=620
   game.issue(game.Cmd.BUY_GUN+1,a.p)
   game.issue(game.Cmd.TUNE+1,a.p)
   a.ammo[1]=2
   a.p=a.home
  if scene=="smoke": game.hud.armory_slot=6
  if scene=="full":
   a.gold=5000
   game.hud.armory_slot=0
   for i in 9: game.issue(game.Cmd.BUY_GUN+i,a.p)
   for j in 3:
    game.issue(game.Cmd.SWIFT_ARMOR,a.p)
    game.issue(game.Cmd.TUNE,a.p)
   for i in 4: game.issue(game.Cmd.POWER+i,a.p)
  game.camera(.016)
  w.render(game.sim,1,.016)
  game.hud.queue_redraw()
  await capture(scene)
  if scene=="upgrade": root.get_texture().get_image().save_webp("res://.tmp/shot/armory.webp",false,.94)
 game.queue_free()
 await process_frame
 quit(result)
