from edit import edit
edit('champion.gd',(''' var shoulder=rig.get_bone_global_pose(bones[arm]).origin''',''' var pole=Vector3(-.55 if side=="Right" else .55,-1.,-.12)
 solve_limb(arm,elbow,hand,wrist,pole)

func solve_limb(arm,elbow,hand,wrist,pole):
 var shoulder=rig.get_bone_global_pose(bones[arm]).origin'''),(' var pole=Vector3(-.55 if side=="Right" else .55,-1.,-.12).slide(axis).normalized()',' pole=pole.slide(axis).normalized()'),
('func animate(actor,overlay,','''# The imported clips run straight ahead. When facing independently of
# travel, plant each ankle along the ground track while the torso aims.
func footwork(actor,duck,air,settle,crawl):
 var travel=actor.travel
 var side_step=smoothstep(.12,.7,absf(travel.x))
 var blend=maxf(duck,maxf(side_step,smoothstep(.03,.6,-travel.z)))
 blend*=actor.pace*(1.-smoothstep(0.,.25,air))*(1.-settle)*(1.-crawl)
 if blend<.001: return
 var hips=bones.Hips
 var base=rig.get_bone_rest(hips)
 var center=rig.get_bone_pose_position(hips)
 var bob=.036*cos(actor.phase*2.)-.105-.32*duck
 var goal=base.origin+Vector3(.044*sin(actor.phase-.94),bob,-.045*duck)
 rig.set_bone_pose_position(hips,center.lerp(goal,blend))
 rig.set_bone_pose_rotation(hips,rig.get_bone_pose_rotation(hips).slerp(base.basis.get_rotation_quaternion(),blend))
 for side in ["Left","Right"]:
  var sign_x=1. if side=="Left" else -1.
  var step=actor.phase+(PI if sign_x<0. else 0.)
  var swing=maxf(0.,cos(step))
  var foot=bones[side+"Foot"]
  var rest=rig.get_bone_global_rest(foot)
  var target=rest.origin
  # Shorter lateral steps and a wider stance keep the knees apart.
  target.x+=sign_x*.052*side_step+.19*travel.x*sin(step)
  target.z+=travel.z*sin(step)*(.365-.12*duck)
  target.y+=swing*swing*(.19-.08*duck)
  var ankle=rig.get_bone_global_pose(foot)
  var toe=Basis(Vector3.RIGHT,-.23*swing*sin(step))*rest.basis
  var level=ankle.basis.get_rotation_quaternion().slerp(toe.get_rotation_quaternion(),blend)
  solve_limb(side+"UpLeg",side+"Leg",side+"Foot",ankle.origin.lerp(target,blend),Vector3(sign_x*.26,0.,1.))
  var parent=rig.get_bone_global_pose(bones[side+"Leg"]).basis
  rig.set_bone_pose_rotation(foot,(parent.get_rotation_quaternion().inverse()*level).normalized())

func animate(actor,overlay,'''),('  var pivot=rig.get_bone_pose_position(bones.Hips)','  footwork(actor,duck,air,settle,crawl)\n  var pivot=rig.get_bone_pose_position(bones.Hips)'),
('  rotation.x=1.44*crawl\n  position=Vector3.UP*lerpf(pivot.y,.22,crawl)-basis*pivot','''  rotation.x=1.44*crawl
  var slide=.052*crawl*actor.pace*sin(actor.phase)
  position=Vector3(slide,lerpf(pivot.y,.22,crawl),0.)-basis*pivot
  twist+=.11*crawl*actor.pace*sin(actor.phase-.48)
  lean+=.045*crawl*actor.pace*cos(2.*actor.phase)'''),
('  if crawl>0.:','  if crawl>0.001:'),('    rotate_joint(side+"UpLeg",Vector3(-.12*actor.pace*(1.+step),0.,(.2 if side=="Left" else -.2))*crawl)\n    rotate_joint(side+"Leg",Vector3(.16+.3*actor.pace*(1.+step),0,0)*crawl)','''    var flare=(.19+.17*actor.pace*(1.+step))*(1. if side=="Left" else -1.)
    blend_joint(side+"UpLeg",Vector3(-.18*actor.pace*(1.+step),0.,flare),crawl)
    blend_joint(side+"Leg",Vector3(.17+.36*actor.pace*(1.+step),0,0),crawl)'''),
('# Aim in the parent','''func blend_joint(key,angles,weight):
 var id=bones[key]
 var from=rig.get_bone_pose_rotation(id)
 rotate_joint(key,angles)
 rig.set_bone_pose_rotation(id,from.slerp(rig.get_bone_pose_rotation(id),weight))

# Aim in the parent'''))
