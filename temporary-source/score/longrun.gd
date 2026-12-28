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
var worst_frame=0
func _initialize():
 root.add_child(score)
func _process(dt):
 if finished: return false
 var elapsed=(Time.get_ticks_msec()-start)/1000.
 var section=int(elapsed/185.)%3
 var interval=[11.37,3.88,1.15][section]
 var i=int(elapsed/interval)
 score.zone=[0,2,3,1,4,1,2,0,3,4][i%10]
 score.pressure=clampf(5.5+9.*sin(elapsed*(.26+section*.21)),0.,12.)
 var stamp=Time.get_ticks_usec()
 score.mix_layers(dt,.32)
 worst_frame=maxi(worst_frame,Time.get_ticks_usec()-stamp)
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
  print("elapsed ",int(elapsed)," wraps ",wraps," joins ",joins," checks ",checks," max skew ",peak," errors ",errors," peak streams ",limit," max mix us ",worst_frame)
  last_report=int(elapsed/60.)
  worst_frame=0
 if elapsed>=duration:
  finished=true
  finish()
 return false
func finish():
 score.silence()
 score.queue_free()
 await create_timer(.3).timeout
 quit(int(errors>0))
