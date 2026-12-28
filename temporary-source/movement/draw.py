from edit import edit
edit("champion.gd",(' if role=="king":\n  twist=', ''' if role=="archer":
  twist=.12-.48*wind-.3*drive+.11*reaction
  lean=.065+weight*.13-.085*wind-.12*impact
 if role=="king":
  twist='''),(' if brace>.001:', ''' if role=="archer":
  var ready=actor.pulse(1.-actor.action,0.,.24,.96)
  var draw=actor.pulse(1.-actor.action,.15,.39,.56)
  var height=rig.get_bone_global_pose(bones.RightArm).origin.y
  var rest=rig.get_bone_global_pose(bones.RightHand).origin
  reach("Right",rest.lerp(Vector3(-.12,height-.045,.73),ready))
  var loose=rig.get_bone_global_pose(bones.LeftHand).origin
  var pull=Vector3(.045+.12*draw,height-.08+.14*draw,.47-.41*draw)
  reach("Left",loose.lerp(pull,ready))
 if brace>.001:'''),('   angle=Vector3(.13,.46,.18)','   angle=Vector3(.13,.46,.18).lerp(Vector3(-.04,0.,.04),actor.pulse(1.-actor.action,0.,.24,.96))'))
edit('gait.gd',('   "king": duration=.88','   "king": duration=.88\n   "archer","scout": duration=.84'))
edit('warrior_visual.gd',('    mesh.surface_set_normal(Vector3.UP)\n    mesh.surface_add_vertex(Vector3((2.81+width*(2.*t-1.))*side,1.48,sign_z*z))','''    var pitch=.62*side
    mesh.surface_set_normal(Vector3.UP.rotated(Vector3.RIGHT,pitch))
    var edge=Vector3((2.81+width*(2.*t-1.))*side,0.,sign_z*z)
    mesh.surface_add_vertex(edge.rotated(Vector3.RIGHT,pitch)+Vector3.UP*1.48)'''))
edit('.tmp/movement/study.gd',('  var martial=preload("res://warrior_visual.gd").new()\n  if role=="warrior":','  var martial\n  if role=="warrior":\n   martial=preload("res://warrior_visual.gd").new()'),('  else: martial.free()','  if role=="villager": world.mesh_node(world.kit.grain0,Vector3(0,1.18,-.36),actor).name="Grain"'),('   if role=="warrior": martial.update(actor,state,t)','''   if role=="warrior": martial.update(actor,state,t)
   if role=="villager": actor.get_node("Grain").visible=state.cargo>0'''),('6.5 if horse or role=="warrior" else','8.9 if role=="warrior" else 6.5 if horse else'))
