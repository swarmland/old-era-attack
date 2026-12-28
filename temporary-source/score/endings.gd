extends SceneTree
const Score=preload("res://score.gd")
var score=Score.new()
func _initialize():
 run.call_deferred()
func run():
 root.add_child(score)
 for i in score.players.size(): score.players[i].stream=score.stream(i)
 var errors=0
 var passes=0
 # Move the first beat through different positions in the audio buffer.
 for trial in 60:
  var offset=.35+trial%11*.037
  AudioServer.lock()
  for v in score.players: v.play(Score.PERIOD-offset)
  AudioServer.unlock()
  await create_timer(1.12+trial%5*.04).timeout
  AudioServer.lock()
  var ref=score.players[0].get_playback_position()
  for v in score.players:
   var t=v.get_playback_position()
   if t>1.5 or absf(t-ref)>.04: errors+=1
   else: passes+=1
  AudioServer.unlock()
  score.silence()
  await create_timer(.24).timeout
  for v in score.players:
   if v.playing: errors+=1
 print("Wraps: ",passes," errors: ",errors)
 score.queue_free()
 await create_timer(.3).timeout
 quit(int(errors>0))
