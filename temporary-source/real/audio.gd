extends SceneTree
func _initialize(): run.call_deferred()
func run():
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
 var a={role=1,hp=100,lift=0.,prone=false,duck=0.,p=Vector2.ZERO}
 await create_timer(.25).timeout
 bus.set_recording_active(true)
 for p in [Vector2(0,0),Vector2(24.,15.*(1.-smoothstep(9.,69.,24.))),Vector2(-1.4,-6.)]:
  a.p=p
  for i in 4:
   bank.footstep(a)
   await create_timer(.38).timeout
 for axis in [Vector2.RIGHT,Vector2.LEFT]:
  bank.battle([[Vector2(5,0),Vector2(6,0),Color.YELLOW,0.]],eye,Vector2.ZERO,axis)
  await create_timer(.93).timeout
 bank.cue("triumph",-9.)
 await create_timer(3.45).timeout
 bank.cue("lament",-9.)
 await create_timer(4.4).timeout
 bus.set_recording_active(false)
 var audio=bus.get_recording()
 print("audio ",audio.get_length()," ",audio.save_to_wav("res://.tmp/real/test.wav"))
 quit()
