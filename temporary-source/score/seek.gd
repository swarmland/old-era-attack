extends SceneTree
const Score=preload("res://score.gd")
func _initialize(): run.call_deferred()
func run():
 var s=Score.new()
 root.add_child(s)
 for i in s.players.size(): s.players[i].stream=s.stream(i)
 for t in [0.,1.,4.5,22.4,61.1,62.4,62.5,62.6,62.7,62.8,62.9,63.,63.1,63.2,63.3,63.4,73.,89.,94.9,95.9]:
  var start=Time.get_ticks_usec()
  for v in s.players: v.play(t)
  var us=Time.get_ticks_usec()-start
  await create_timer(.16).timeout
  var offsets=[]
  for v in s.players:
   offsets.append(roundi(wrapf(v.get_playback_position()-t,-Score.PERIOD*.5,Score.PERIOD*.5)*1000))
   v.stop()
  print(t,"  ",us," us  ",offsets)
  await create_timer(.08).timeout
 s.queue_free()
 await create_timer(.2).timeout
 quit()
