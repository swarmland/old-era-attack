extends SceneTree
var failed=false

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  push_error(label)
  failed=true

func _initialize(): run.call_deferred()

func run():
 var world=preload("res://world.gd").new()
 root.add_child(world)
 var actors=[]
 for team in 2:
  var actor=world.Gait.new()
  world.add_child(actor)
  actor.assemble(world,"warrior"+str(team),team)
  actors.append(actor)
  var model=actor.champion_rig
  check(model!=null,"Vanguard loads the rig on team "+str(team))
  if not model: continue
  check(model.rig.get_bone_count()==28 and model.mesh.skin!=null,"Skinned Vanguard")
  var mat=model.mesh.material_override
  check(mat.get_shader_parameter("ember")==bool(team),"Correct faction dye")
  for slot in ["dye","tooling","finish"]:
   check(mat.get_shader_parameter(slot).get_width()>=2048,"PBR map "+slot)
  var unit={k="warrior",hit=0.,wait=0.,cd=[0.,0.,0.,0.]}
  var knee=model.bones.LeftLeg
  var initial=model.rig.get_bone_pose_rotation(knee)
  var bent=false
  var step=false
  for frame in 60:
   if actor.pose(unit,Vector3.BACK*.06,1./60.,null): step=true
   if model.rig.get_bone_pose_rotation(knee).angle_to(initial)>.35: bent=true
  check(step and bent,"Locomotion bends the rig and triggers footfalls")
  var grip=model.equipment[0].position
  unit.wait=.8
  for frame in 8: actor.pose(unit,Vector3.ZERO,.016,null)
  check(model.equipment[0].position.distance_to(grip)>.2,"Swing moves the hand prop")
 if not failed:
  check(actors[0].body.mesh==actors[1].body.mesh,"Both banners share the heavy mesh")
  check(actors[0].champion_rig.rig!=actors[1].champion_rig.rig,"Separate skeletons")
 for group in preload("res://render_cast.gd").GROUPS.values():
  for key in group:
   var actor=world.Gait.new()
   world.add_child(actor)
   actor.assemble(world,key,3)
   var model=actor.champion_rig
   check(model!=null and model.mesh.skin!=null,key+" boots with a skinned model")
   if not model: continue
   var unit={k=key.left(-1),hit=.1,wait=0.}
   var before=model.rig.get_bone_global_pose(model.bones.RightHand)
   for frame in 24:
    if frame==7: unit.wait=.8
    actor.pose(unit,Vector3.BACK*.05,.016,null)
   var after=model.rig.get_bone_global_pose(model.bones.RightHand)
   check(after.is_finite() and after.origin.distance_to(before.origin)>.01,key+" animates under load")
   if key=="archon0":
    unit.k="wizard"
    unit.spell={pulses=0,slot=2}
    actor.pose(unit,Vector3.ZERO,.016,null)
    check(model.rig.get_bone_pose_position(model.bones.Hips).y<.4 and not model.equipment[0].visible,"Meditation sits the elf and hides the staff")
    unit.spell={}
    actor.pose(unit,Vector3.ZERO,.016,null)
    check(model.rig.get_bone_pose_position(model.bones.Hips).y>.8 and model.equipment[0].visible,"Ending meditation restores the stance and staff")
   actor.queue_free()
 world.queue_free()
 await process_frame
 quit(1 if failed else 0)
