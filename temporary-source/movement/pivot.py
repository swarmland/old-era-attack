from edit import edit
edit("champion.gd",('''  var ankle=rig.get_bone_global_pose(foot)
  var toe=Basis(Vector3.RIGHT,-.23*swing*sin(step))*rest.basis
  var level=ankle.basis.get_rotation_quaternion().slerp(toe.get_rotation_quaternion(),blend)
  solve_limb(side+"UpLeg",side+"Leg",side+"Foot",ankle.origin.lerp(target,blend),Vector3(sign_x*.26,0.,1.))
  var parent=rig.get_bone_global_pose(bones[side+"Leg"]).basis
  rig.set_bone_pose_rotation(foot,(parent.get_rotation_quaternion().inverse()*level).normalized())''','''  plant(side,target,Vector3(-.23*swing*sin(step),0.,0.),blend)

func plant(side,target,tilt,weight):
 var foot=bones[side+"Foot"]
 var ankle=rig.get_bone_global_pose(foot)
 var toe=Basis.from_euler(tilt)*bind[side+"Foot"]
 var level=ankle.basis.get_rotation_quaternion().slerp(toe.get_rotation_quaternion(),weight)
 var pole=Vector3(.26 if side=="Left" else -.26,0.,1.)
 solve_limb(side+"UpLeg",side+"Leg",side+"Foot",ankle.origin.lerp(target,weight),pole)
 var parent=rig.get_bone_global_pose(bones[side+"Leg"]).basis
 rig.set_bone_pose_rotation(foot,(parent.get_rotation_quaternion().inverse()*level).normalized())

# Transfer weight to the leading leg. The back foot stays under the
# pelvis when bracing and pushes off during a strike.
func combat_stance(actor,brace):
 var intensity=maxf(brace,maxf(actor.strike,maxf(actor.windup,actor.follow)))
 var amount=intensity*(1.-smoothstep(.1,.72,actor.pace))
 if amount<.001: return
 var lead=1. if actor.reverse or brace>.05 else -1.
 var hips=bones.Hips
 var center=rig.get_bone_pose_position(hips)
 var drive=.16*actor.strike-.1*actor.windup+.075*actor.follow
 center+=Vector3(.045*lead,-.084-.043*brace,drive)*amount
 rig.set_bone_pose_position(hips,center)
 for side in ["Left","Right"]:
  var sign_x=1. if side=="Left" else -1.
  var front=sign_x==lead
  var goal=rig.get_bone_global_rest(bones[side+"Foot"]).origin
  goal.x+=.061*sign_x
  goal.z+=.19+.14*actor.strike if front else -.09
  goal.y+=.065*actor.windup if front else .052*actor.strike
  plant(side,goal,Vector3(0. if front else .17*actor.strike,.12*sign_x,0.),amount)

# Pivot around alternate feet instead of spinning on straight legs.
func pivot_step(angle,weight):
 var hips=bones.Hips
 var center=rig.get_bone_rest(hips).origin
 var beat=sin(angle)
 center+=Vector3(.073*beat,-.145+.044*cos(angle*2.),0.)
 rig.set_bone_pose_position(hips,rig.get_bone_pose_position(hips).lerp(center,weight))
 blend_joint("Hips",Vector3(0.,.28*cos(angle),.036*beat),weight)
 blend_joint("Spine",Vector3(.13,-.21*cos(angle-.56),-.13*beat),weight)
 blend_joint("Spine2",Vector3(.055,-.12,.085*beat),weight)
 blend_joint("Head",Vector3(-.13,.28+.15*sin(angle-.7),-.064*beat),weight)
 for side in ["Left","Right"]:
  var sign_x=1. if side=="Left" else -1.
  var raise=maxf(0.,-sign_x*beat)
  var goal=rig.get_bone_global_rest(bones[side+"Foot"]).origin
  goal+=Vector3(sign_x*(.045-.14*raise),.15*raise,.19*cos(angle))
  plant(side,goal,Vector3(.26*raise,.18*sign_x+.31*cos(angle),0.),weight)'''),
(' var brace=actor.guard_weight\n',''' var brace=actor.guard_weight
 if role in ["warrior","reaver","stonewarden","sun_knight","guard","warden","soldier"] and not steed:
  combat_stance(actor,brace)
'''))
edit('warrior_visual.gd',('  actor.rotation.y=dance_start+TAU*(.33*t+.23*t*t)','''  var spin=TAU*(.33*t+.23*t*t)
  actor.rotation.y=dance_start+spin'''),('  axes.position.y=dip','''  axes.position.y=dip
  axes.rotation.z=.115*extend*sin(spin-.23)'''),('   var reach=1.95*axes.scale.x/actor.scale.x','   actor.champion_rig.pivot_step(spin,extend)\n   var reach=1.95*axes.scale.x/actor.scale.x'),('   actor.champion_rig.reach("Right",Vector3(-reach,height,0))\n   actor.champion_rig.reach("Left",Vector3(reach,height,0))','''   var bank=.98*sin(axes.rotation.z)/actor.scale.y
   actor.champion_rig.reach("Right",Vector3(-reach,height-bank,0))
   actor.champion_rig.reach("Left",Vector3(reach,height+bank,0))'''))
