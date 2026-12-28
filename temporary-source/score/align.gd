extends SceneTree
const Score=preload("res://score.gd")
var music=Score.new()
var tick=0
var elapsed=0.
var finished=true
var recordings=[]
func _initialize(): start.call_deferred()
func start():
 root.add_child(music)
 music.zone=music.CROWN
 for i in 2:
  var bus="solo"+str(i)
  AudioServer.add_bus()
  AudioServer.set_bus_name(i+1,bus)
  var rec=AudioEffectRecord.new()
  AudioServer.add_bus_effect(i+1,rec)
  music.players[i].bus=bus
  recordings.append(rec)
  rec.set_recording_active(true)
 music.mix_layers(3.,.8)
 finished=false
func _process(dt):
 if finished: return false
 elapsed+=dt
 var group=int(elapsed/5.)
 if group!=tick:
  tick=group
  music.zone=tick%2
  print("switch ",tick," ",elapsed," at ",music.players[music.anchor].get_playback_position())
 music.mix_layers(dt,.8)
 if elapsed>=214.:
  finished=true
  finish()
 return false
func finish():
 for i in 2: recordings[i].set_recording_active(false)
 for i in 2:
  var x=recordings[i].get_recording()
  print(x.get_length()," ",x.save_to_wav("res://.tmp/score/align"+str(i)+".wav"))
 music.silence()
 music.queue_free()
 await create_timer(.5).timeout
 quit()
