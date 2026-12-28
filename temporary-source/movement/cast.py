from edit import edit
edit('gait.gd',('var channeling=false','var channeling=false\nvar meditation=0.'),('  var complete=last_cast_end>=0.', '  var complete=meditation<=0. and last_cast_end>=0.'),('  champion_rig.animate(self,overlay,hit,duck,air,settle,seated,','''  meditation=move_toward(meditation,float(seated),dt*(1.66 if seated else 2.45))
  champion_rig.animate(self,overlay,hit,duck,air,settle,'''))
edit('champion.gd',('settle=0.,seated=false,crawl=0.', 'settle=0.,crawl=0.'),(''' if seated:
  lean=.08+breath
  twist=0.
  rig.set_bone_pose_position(bones.Hips,Vector3(hip.x,.34+breath,hip.z))
  for side in ["Left","Right"]:
   var outward=1. if side=="Left" else -1.
   rotate_joint(side+"UpLeg",Vector3(-1.64,outward*.78,0))
   rotate_joint(side+"Leg",Vector3(1.96,-outward*.82,0))
   rotate_joint(side+"Foot",Vector3(-.38,0,0))''',''' var seat=smoothstep(0.,1.,actor.meditation)
 if seat>0.:
  # Fold the knees first. Lowering the pelvis linearly would bury
  # the feet halfway through sitting or standing.
  var fold=sin(PI*seat)
  lean=lerpf(lean,.08+breath,seat)+.32*fold
  twist*=1.-seat
  var drop=0.
  for side in ["Left","Right"]:
   var outward=1. if side=="Left" else -1.
   blend_joint(side+"UpLeg",Vector3(-1.64,outward*.78,0),seat)
   blend_joint(side+"Leg",Vector3(1.96,-outward*.82,0),seat)
   blend_joint(side+"Foot",Vector3(-.38,0,0),seat)
   var ankle=bones[side+"Foot"]
   drop+=.5*(rig.get_bone_global_pose(ankle).origin.y-rig.get_bone_global_rest(ankle).origin.y)
  var center=rig.get_bone_pose_position(bones.Hips)-Vector3.UP*drop
  center.y=lerpf(center.y,.34+breath,smoothstep(.55,1.,seat))
  rig.set_bone_pose_position(bones.Hips,center)'''),
(' if role in CASTERS and not seated:', ' if role in CASTERS and seat==0.:'),
('''  var lift=actor.gesture if actor.cast_slot==3 else 0.
  var circle=.14*actor.gesture*sin(actor.breath_time*2.1)
  rotate_joint("RightArm",Vector3(-.14+.36*swing-.49*wind-.36*lift,-.12,.17+circle*.6))
  rotate_joint("RightForeArm",Vector3(-.88+.18*drive,.05,.08))
  rotate_joint("LeftArm",Vector3(-.31-.24*swing-1.18*drive-.42*lift,.2+circle,-.32+.42*wind+circle))
  rotate_joint("LeftForeArm",Vector3(-.48-1.02*wind+.28*drive,-.18,-.2))''','''  var hold=actor.gesture*(1.-seat)
  var lift=hold if actor.cast_slot==3 else 0.
  var gather=hold if actor.cast_slot==0 else 0.
  var point=hold if actor.cast_slot==1 else 0.
  var ward=hold if actor.cast_slot==2 else 0.
  var circle=.14*hold*sin(actor.breath_time*2.1)
  rotate_joint("RightArm",Vector3(-.14+.36*swing-.49*wind-.5*lift+.23*point,-.12,.17+circle*.6+.28*gather))
  rotate_joint("RightForeArm",Vector3(-.88+.18*drive-.21*ward,.05,.08))
  rotate_joint("LeftArm",Vector3(-.31-.24*swing-1.18*drive-.95*lift-.69*point-.24*gather,
   .2+circle+.35*ward,-.32+.42*wind+circle-.72*gather-.32*lift))
  rotate_joint("LeftForeArm",Vector3(-.48-1.02*wind+.28*drive+.77*point+.35*lift,-.18-.64*ward,-.2))
  rotate_joint("LeftHand",Vector3(.35*gather-.59*point+.19*lift,circle,.47*ward+.2*lift))'''),
(''' for prop in equipment: prop.visible=not seated
 if seated:
  reach("Right",Vector3(-.34,.5,.32))
  reach("Left",Vector3(.34,.5,.32))
  return''',''' for prop in equipment: prop.visible=seat<.42
 if seat>0.:
  for side in ["Right","Left"]:
   var palm=rig.get_bone_global_pose(bones[side+"Hand"]).origin
   var knee=Vector3(.34 if side=="Left" else -.34,.5+breath,.32)
   reach(side,palm.lerp(knee,seat))
  if seat>=.42: return'''))
edit('test_champion.gd',('''    check(model.rig.get_bone_pose_position(model.bones.Hips).y<.4''','''    for frame in 18: actor.pose(unit,Vector3.ZERO,.016,null)
    var halfway=model.rig.get_bone_pose_position(model.bones.Hips).y
    check(halfway>.45 and halfway<1.1,"Meditation passes through a bent-knee pose")
    for frame in 24: actor.pose(unit,Vector3.ZERO,.016,null)
    check(model.rig.get_bone_pose_position(model.bones.Hips).y<.4'''),('    unit.spell={}\n    actor.pose(unit,Vector3.ZERO,.016,null)','    unit.spell={}\n    for frame in 32: actor.pose(unit,Vector3.ZERO,.016,null)'))
