from edit import edit
edit('test_motion.gd',(' var rippled=false\n for i in 30:', ' var rippled=false\n # Sample a full running stride including the acceleration from rest.\n for i in 70:'),(''' # Cover an entire gait cycle regardless of the initial step phase.
 for i in 30:
  mage.p.x+=.046
  world.render(sim,2,.016)
  rippled=rippled or not world.impacts.wakes.is_empty()
''',''),(' rig.queue_free()\n\nfunc angle',''' for direction in [Vector3.RIGHT,Vector3.FORWARD,Vector3.LEFT]:
  state.duck=float(direction==Vector3.LEFT)
  var ankle=model.bones.LeftFoot
  var rest=model.rig.get_bone_global_rest(ankle).origin
  var first=0.
  var last=0.
  var lifted=0.
  var low=1.
  for i in 120:
   var contact=rig.pose(state,direction*.06,.016,null)
   if i<35: continue
   var delta=model.rig.get_bone_global_pose(ankle).origin-rest
   if contact:
    if sin(rig.phase)>0.: first=delta.dot(direction)
    else: last=delta.dot(direction)
   lifted=maxf(lifted,delta.y)
   low=minf(low,delta.y)
  check(first>.12 and last<-.12,"Foot plants ahead and trails behind during "+str(direction))
  check(lifted>.085 and low>-.025,"Recovering foot clears the floor during "+str(direction))
 var phase=rig.phase
 rig.pose(state,Vector3.UP,.016,null)
 check(rig.phase==phase,"Terrain height corrections do not trigger steps")
 rig.queue_free()

func angle'''))
edit('test_champion.gd',(' for part in ["RightArm","LeftArm","RightForeArm","LeftForeArm"]:', ''' for part in ["RightArm","LeftArm","RightForeArm","LeftForeArm","RightUpLeg","LeftUpLeg","RightLeg","LeftLeg","RightFoot","LeftFoot"]:'''),('keeps arm lengths','keeps limb lengths'))
