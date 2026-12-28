extends SceneTree
const Sound=preload("res://sound.gd")
const Sight=preload("res://sight.gd")
var sound=Sound.new()
var record=AudioEffectRecord.new()
var hero={id=3,t=0,k="king",p=Vector2.ZERO,role=3,hit=0.}
var sim={clock=0.,winner=-1,u={3:hero}}
var game={me=-1,sim=sim,lobby={staging=false},world={sight=Sight.new()},options=false,eagle=true,focus=Vector2.ZERO}
var elapsed=0.
var last=-1
var done=false
func _initialize():
 seed(37)
 root.add_child(sound)
 sound.enabled=true
 AudioServer.add_bus_effect(0,record)
 record.set_recording_active(true)
 print("capturing mix ",AudioServer.get_mix_rate())
func _process(dt):
 if done: return false
 elapsed+=dt
 sim.clock=elapsed
 var t=int(elapsed)
 game.me=3 if t>=15 else -1
 game.focus=[Vector2(-413,240),Vector2(-431,110),Vector2(-410,-300),Vector2.ZERO,Vector2(0,-46),Vector2(-413,240),Vector2.ZERO,Vector2(-410,-300),Vector2(-431,110),Vector2(0,-46),Vector2(-413,240),Vector2(-413,240),Vector2(-413,240)][mini(12,int(elapsed/16))]
 game.options=t>=116 and t<121
 hero.p=game.focus
 hero.hit=.1 if (t>=54 and t<59 and t%3==0 and elapsed-t<.26) or (t>=68 and t<83) else 0.
 sound.score.update(game,dt,false)
 if t!=last:
  last=t
  if t%16==0: print(t," zone ",sound.score.zone," phase ",sound.score.players[sound.score.anchor].get_playback_position())
  if t==15: sound.cue("start",-12)
  if t in [10,116,121]: sound.cue("click",-14)
  if t in [38,43]: sound.cue("reward",-12)
  if t>=54 and t<65: sound.cue("step",-19)
  if t in [54,57,69,72,77]: sound.cue("clash",-15)
  if t in [70,75,80]: sound.cue("blast",-11)
  if t in [68,78]: sound.cue("roar",-10)
  if t in [71,74,79,82]: sound.cue("shield",-13)
  if t==87: sound.cue("victory",-12)
 if elapsed>208:
  done=true
  finish()
 return false
func finish():
 record.set_recording_active(false)
 var sample=record.get_recording()
 print("length ",sample.get_length()," save ",sample.save_to_wav("res://.tmp/score/game-mix.wav"))
 AudioServer.remove_bus_effect(0,0)
 sound.muted=true
 sound.queue_free()
 await create_timer(.35).timeout
 quit()
