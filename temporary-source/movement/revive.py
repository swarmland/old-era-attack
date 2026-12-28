from edit import edit
edit('gait.gd',('func pose(unit,delta_pos:Vector3,dt:float,overlay,clock=-1.):\n if collapse:','''func recover():
 if collapse:'''),('''  pace=0.
 if unit.hit>last_hit:''','''  pace=0.
  action=0.
  meditation=0.
  guard_weight=0.
  channeling=false
  gesture=0.
  cast_slot=-1
  landing=0.
  previous_height=0.
  turn=0.
  travel=Vector3.ZERO
  if shooting: shooting=ShooterMotion.new()

# Both cameras share the same ground clock, even when the body is hidden.
func ground_step(distance,air,dt):
 var landed=previous_height>0. and air<=0.
 landing=.24 if landed else maxf(0.,landing-dt)
 previous_height=air
 var contact=advance_stride(distance,dt)
 return landed or (contact and air<=0.)

func compression():
 return pulse(.24-landing,0.,.064,.24)

func pose(unit,delta_pos:Vector3,dt:float,overlay,clock=-1.):
 recover()
 if unit.hit>last_hit:'''),(' var footfall=advance_stride(distance,dt)',' var air=unit.get("lift",0.)/stride_scale\n var footfall=ground_step(distance,air,dt)'),(''' var air=unit.get("lift",0.)/stride_scale
 var landed=previous_height>0. and air<=0.
 if landed: landing=.24
 else: landing=maxf(0.,landing-dt)
 previous_height=air
 var settle=pulse(.24-landing,0.,.064,.24)''',' var settle=compression()'),('return (footfall and air<=0.) or landed','return footfall'))
edit('world.gd',('''    var contact=n.advance_stride(distance,dt)
    if b.lift<=0. and (contact or n.previous_height>0.) and not b.prone:''','''    n.recover()
    var contact=n.ground_step(distance,b.lift/maxf(.65,n.scale.y),dt)
    if contact and not b.prone:'''),('    n.previous_height=b.lift\n',''))
edit('arc.gd',('var last_lift=0.\nvar settle=0.\n',''),(''' if a.lift<=0. and last_lift>0.: settle=.25
 else: settle=maxf(0.,settle-dt)
 last_lift=a.lift
 var landing=sin(PI*settle/.25)*settle*4.''',''' var landing=gait.compression() if gait else 0.'''))
edit('test_motion.gd',('view.settle>0.','body.landing>0.'),(' check(rig.phase==phase,"Terrain height corrections do not trigger steps")',''' check(rig.phase==phase,"Terrain height corrections do not trigger steps")
 state.lift=.8
 rig.pose(state,Vector3.RIGHT*.05,.016,null)
 rig.fall(1,.9)
 state.lift=0.
 check(not rig.pose(state,Vector3.ZERO,.016,null) and rig.landing==0.,"Revival clears an interrupted jump without a phantom footfall")'''))
edit('champion.gd',('  var lowering=0.','''  var lowering=0.
  var transition=smoothstep(0.,.62,maxf(duck,maxf(tuck,settle)))'''),('''   rotate_joint(side+"UpLeg",Vector3.RIGHT*(-.5*bend-.25*tuck))
   rotate_joint(side+"Leg",Vector3.RIGHT*bend)
   rotate_joint(side+"Foot",Vector3.RIGHT*(-.5*bend))''','''   blend_joint(side+"UpLeg",Vector3.RIGHT*(-.5*bend-.25*tuck),transition)
   blend_joint(side+"Leg",Vector3.RIGHT*bend,transition)
   blend_joint(side+"Foot",Vector3.RIGHT*(-.5*bend),transition)'''),('  rig.set_bone_pose_position(bones.Hips,hip+Vector3.UP*(air-lowering*(1.-tuck)))','''  var origin_hip=rig.get_bone_pose_position(bones.Hips)
  var lowered=hip-Vector3.UP*lowering*(1.-tuck)
  rig.set_bone_pose_position(bones.Hips,origin_hip.lerp(lowered,transition)+Vector3.UP*air)'''))
edit("test_sound.gd",(' bank.queue_free()',' bank.muted=true\n await create_timer(.1).timeout\n bank.queue_free()'))
