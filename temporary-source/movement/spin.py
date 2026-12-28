from edit import edit
edit('warrior_visual.gd',('  axes.position.y=dip\n  axes.rotation.z=.115*extend*sin(spin-.23)\n  axes.scale.x=.55+.45*extend','''  axes.rotation.z=.115*extend*sin(spin-.23)
  axes.scale.x=.55+.45*extend
  # Bank around the grips, not around the ground under the actor.
  axes.position=Vector3.UP*(1.48+dip)-axes.basis.y*1.48'''))
edit("champion.gd",(".15*raise,.19*cos(angle)",".15*raise,-.19*cos(angle)"))
edit("test_motion.gd",(' guard.queue_free()\n\nfunc check_company', ''' var dance=preload("res://warrior_visual.gd").new()
 dance.setup(guard)
 guard.rotation.y=.81
 state.hp=100.
 state.guard_until=0.
 state.dance_until=8.
 var feet=[]
 var stride=guard.champion_rig
 for frame in 121:
  var t=4.+frame/30.
  guard.pose(state,Vector3.ZERO,1./30.,null,t)
  dance.update(guard,state,t)
  if frame==0: check(absf(guard.rotation.y-.81)<.001,"Spin begins at current facing")
  if frame in range(10,110):
   var diff=stride.rig.get_bone_global_pose(stride.bones.LeftFoot).origin.y-stride.rig.get_bone_global_pose(stride.bones.RightFoot).origin.y
   feet.append(diff)
 check(feet.min()<-.09 and feet.max()>.09,"Warrior pivots on both feet during the spin")
 check(not dance.axes.visible and stride.equipment[0].visible,"Ordinary equipment returns on the final beat")
 guard.queue_free()

func check_company'''))
