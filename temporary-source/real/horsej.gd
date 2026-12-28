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
 var terrain=Slope.new()
 terrain.crowns=[{summit={p=Vector2.ZERO}}]
 terrain.show_fragments=true
 terrain.fragments=world.arcana.fragments
 terrain.index_fragments()
 var rig=mount.rig
 for foot in [mount.hooves[0],mount.hooves[1]]:
  var j=foot
  while j>=0:
   print(j," ",rig.get_bone_name(j)," ",actor.to_local(rig.to_global(rig.get_bone_global_pose(j).origin)))
   j=rig.get_bone_parent(j)
 game.queue_free()
 quit()
