extends SceneTree
func _initialize(): run.call_deferred()
func run():
 Engine.max_fps=60
 seed(108)
 var bus=AudioEffectRecord.new()
 bus.format=AudioStreamWAV.FORMAT_16_BITS
 AudioServer.add_bus_effect(0,bus)
 var bank=preload("res://sound.gd").new()
 root.add_child(bank)
 bank.enabled=true
 var eye=preload("res://sight.gd").new()
 eye.observers.append(Vector2.ZERO)
 eye.radii.append(35.*35.)
 eye.cells[Vector2i.ZERO]=[0]
 eye.cells[Vector2i(-1,-1)]=[0]
 await create_timer(.25).timeout
 bus.set_recording_active(true)
 var grass=Vector2.ZERO
 var road=Vector2(24.,15.*(1.-smoothstep(9.,69.,24.)))
 var ford=Vector2(-1.4,-6.)
 for contact in [[grass,false,3.],[grass,true,3.],[road,true,-3.],[ford,true,-3.],[grass,true,12.]]:
  var point=contact[0]
  var mounted=contact[1]
  var listener=point-Vector2.RIGHT*contact[2]
  print("CUE ",bank.footing(point,mounted)," offset ",contact[2])
  for i in 4:
   bank.march(PackedVector2Array([point]),mounted,eye,listener,Vector2.RIGHT)
   await create_timer(.36).timeout
  await create_timer(.22).timeout
 bus.set_recording_active(false)
 var audio=bus.get_recording()
 print("audio ",audio.get_length()," ",audio.save_to_wav("res://.tmp/real/march333.wav"))
 quit()
