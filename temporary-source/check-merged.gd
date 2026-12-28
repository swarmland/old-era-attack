extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var world=preload("res://world.gd").new()
 root.add_child(world)
 var actor=world.Gait.new()
 world.add_child(actor)
 actor.assemble(world,"warrior0",0)
 var fx=preload("res://warrior_visual.gd").new()
 fx.setup(actor)
 var unit={hp=100,k="warrior",hit=0.,wait=0.,dance_until=4.}
 actor.pose(unit,Vector3.ZERO,.016,null)
 fx.update(actor,unit,1.)
 var model=actor.champion_rig
 var hand=model.rig.get_bone_global_pose(model.bones.RightHand).origin
 print("Spin ",hand," ",fx.axes.visible," ",model.equipment[0].visible)
 var valid=hand.x<-.55 and fx.axes.visible and not model.equipment[0].visible
 unit.dance_until=0.
 actor.pose(unit,Vector3.ZERO,.016,null)
 fx.update(actor,unit,5.)
 valid=valid and not fx.axes.visible and model.equipment[0].visible
 print("Spin and recovery ",valid)
 world.queue_free()
 await process_frame
 quit(0 if valid else 1)
