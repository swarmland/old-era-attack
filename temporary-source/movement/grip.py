from edit import edit
edit("warrior_visual.gd",("var axes=Node3D.new()","var axes=Node3D.new()\nvar handles=[]"),(''' shape(axes,shaft,Vector3(side*1.95,1.48,0),material(Color("a65d2b"))).rotation.z=PI*.5''',''' var wood=material(Color("75412a"))
 wood.emission_energy_multiplier=.08
 var handle=shape(axes,shaft,Vector3(side*1.95,1.48,0),wood)
 handle.rotation.z=PI*.5
 handles.append(handle)'''),('func update(actor,b,now,between=0.):','''# Arm span varies between lineages. Anchor each prop to the solved hand
# rather than the unreachable target on the far side of the arc.
func attach_grips(model):
 var local=axes.global_transform.affine_inverse()*model.rig.global_transform
 for i in 2:
  var hand=model.bones.RightHand if i==0 else model.bones.LeftHand
  var grip=local*model.rig.get_bone_global_pose(hand).origin
  var tip=Vector3(-2.87 if i==0 else 2.87,1.48,0.)
  var axis=grip.direction_to(tip)
  var base=grip-axis*.105
  var rotation=Basis(Quaternion(Vector3.UP,axis))
  var length=base.distance_to(tip)
  handles[i].transform=Transform3D(rotation.scaled_local(Vector3(1.,length/2.1,1.)),base.lerp(tip,.5))

func update(actor,b,now,between=0.):'''),('   actor.champion_rig.reach("Left",Vector3(reach,height+bank,0))','   actor.champion_rig.reach("Left",Vector3(reach,height+bank,0))\n   attach_grips(actor.champion_rig)'))
edit("test_motion.gd",(' var feet=[]\n var stride=guard.champion_rig',' var feet=[]\n var attached=true\n var stride=guard.champion_rig'),('  if frame in range(10,110):','''  if frame<120:
   for i in 2:
    var handle=dance.handles[i]
    var bone=stride.bones.RightHand if i==0 else stride.bones.LeftHand
    var palm=stride.rig.to_global(stride.rig.get_bone_global_pose(bone).origin)
    var end=handle.to_global(Vector3.DOWN*1.05)
    attached=attached and palm.distance_to(end)<.12
  if frame>=10 and frame<110:'''),(' check(feet.min()<-.09',' check(attached,"Both grips stay in contact through extension and recovery")\n check(feet.min()<-.09'))
