extends SceneTree
const Score=preload("res://score.gd")
var score=Score.new()
var start=Time.get_ticks_msec()
var duration=int(OS.get_cmdline_user_args()[0])
var last_report=-1
var peak=0.
var errors=0
var checks=0
var wraps=0
var previous=0.
var joins=0
var mask=0
var limit=0
var finished=false
var rests=0
var resting=false
var visits={}
var worst_frame=0
func _initialize():
 root.add_child(score)
func _process(dt):
 if finished: return false
 var elapsed=(Time.get_ticks_msec()-start)/1000.
 var cycle=int(elapsed/417.)
 var local=fposmod(elapsed,417.)
 if local<323.:
  score.zone=cycle%4
  score.pressure=0.
 elif local<363.:
  score.zone=4
  score.pressure=clampf(8.+8.*sin(elapsed*.57),0.,12.)
 else:
  score.zone=int(elapsed/1.48)%5
  score.pressure=clampf(4.+10.*sin(elapsed*.85),0.,12.)
 var stamp=Time.get_ticks_usec()
 score.mix_layers(dt,.32)
 worst_frame=maxi(worst_frame,Time.get_ticks_usec()-stamp)
 var now=score.anchor==score.STILLWATER
 if now and not resting: rests+=1
 resting=now
 visits[score.anchor]=true
 var ref=score.players[score.anchor].get_playback_position()
 if ref+Score.PERIOD/2.<previous: wraps+=1
 previous=ref
 var playing=0
 for j in score.players.size():
  var v=score.players[j]
  if not v.playing: continue
  playing+=1
  if not mask&(1<<j): joins+=1
  if score.gains[j]<.07: continue
  var phase=v.get_playback_position()
  var err=absf(wrapf(phase-ref,-Score.PERIOD*.5,Score.PERIOD*.5))
  if err>.04:
   # The test's own read can straddle a mix. Recheck both under one lock.
   AudioServer.lock()
   ref=score.players[score.anchor].get_playback_position()
   phase=v.get_playback_position()
   AudioServer.unlock()
   err=absf(wrapf(phase-ref,-Score.PERIOD*.5,Score.PERIOD*.5))
  peak=maxf(peak,err)
  checks+=1
  if err>.04:
   errors+=1
   if errors<5: print("desync ",elapsed," ",j," ",phase," ",ref)
 mask=0
 for j in score.players.size():
  if score.players[j].playing: mask|=1<<j
 limit=maxi(limit,playing)
 if last_report!=int(elapsed/60.) or elapsed>=duration:
  print("elapsed ",int(elapsed)," wraps ",wraps," joins ",joins," checks ",checks," max skew ",peak," errors ",errors," peak streams ",limit," rests ",rests," max mix us ",worst_frame)
  last_report=int(elapsed/60.)
  worst_frame=0
 if elapsed>=duration:
  finished=true
  finish()
 return false
func finish():
 print("anchor visits ",visits)
 score.silence()
 score.queue_free()
 await create_timer(.3).timeout
 quit(int(errors>0))
