from edit import edit
edit(".tmp/movement/study.gd",('   if role=="villager": actor.get_node("Grain").visible=state.cargo>0','''   if role=="villager":
    var grain=actor.get_node("Grain")
    grain.visible=state.cargo>0
    grain.position=Vector3(.046*sin(actor.phase)*actor.pace,1.18+.034*cos(2.*actor.phase)*actor.pace,-.36)
    grain.rotation=Vector3(.22*actor.burden,.08*sin(actor.phase)*actor.pace,-.065*actor.turn)'''),('8.9 if role=="warrior"', '9.55 if role=="warrior"'),('else 4.88+.71*state.lift','else 5.54 if role in ["archon","wizard"] else 4.88+.71*state.lift'),(' world.queue_free()', ''' var m=preload("res://match.gd").new()
 var flyer=world.Veyra.new()
 world.add_child(flyer)
 flyer.assemble(world,true)
 var young={id=256,phase=1.2,wait=1.,hit=0.,face=1.}
 for frame in 150:
  var t=frame*DT
  m.clock=t
  young.wait=1.6-fmod(t+.2,1.6)
  young.face=1.26*sin(t*1.23)
  flyer.rotation.y=lerp_angle(flyer.rotation.y,young.face,.12)
  flyer.position=Vector3(-22.+1.15*sin(t*1.14),0.,t)
  flyer.pose(m,young,DT)
  var center=flyer.position+Vector3.UP*m.Dragon.height(young,t)
  cam.position=center+Vector3(-2.,.29,4.6)
  cam.look_at(center)
  await process_frame
  await RenderingServer.frame_post_draw
  var img=root.get_texture().get_image()
  img.save_jpg("res://.tmp/movement/frames/%04d.jpg"%index,.96)
  index+=1
 print("Flight ",index)
 world.queue_free()'''))
