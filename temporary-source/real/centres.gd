extends SceneTree
const Slope=preload("res://arcana_art.gd")

var failed=false
func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failed=true
  push_error(label)

func _initialize(): run.call_deferred()
func run():
 var game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.pick=2
 game.start("solo",false)
 var world=game.world
 var actor=world.Gait.new()
 world.add_child(actor)
 actor.assemble(world,"cavalry0",14)
 var mount=actor.champion_rig.steed
 print("SHOES ",mount.rest_shoes)
 actor.pace=.83
 for j in 24:
  actor.phase=j*TAU/24.
  mount.trot(actor,null)
  var points=[]
  for i in [2,3]:
   var foot=mount.sole_centre(mount.rig.global_transform,i)
   points.append(Vector2(foot.z,foot.y).snapped(Vector2.ONE*.001))
  print("GAIT ",j," ",points)
 game.queue_free()
 await process_frame
 quit()
