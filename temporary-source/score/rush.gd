extends SceneTree
const Score=preload("res://score.gd")
var s=Score.new()
var elapsed=0.
var worst=0.
var last=-1
var limit=float(OS.get_cmdline_user_args()[0])
var wraps=0
var prev=0.
var count=0
var errors=0
var active=0
func _initialize():
 root.add_child(s)
func _process(dt):
 elapsed+=dt
 var i=int(elapsed/0.57)
 s.zone=[0,2,3,1,4,1,2,0,3,4][i%10]
 s.pressure=clampf(6.+8.*sin(elapsed*3.7),0.,12.)
 s.mix_layers(dt*8.,.32)
 var ref=s.players[s.anchor].get_playback_position()
 if ref+Score.PERIOD/2.<prev: wraps+=1
 prev=ref
 var n=0
 for j in s.players.size():
  var v=s.players[j]
  if v.playing: n+=1
  if not v.playing or s.gains[j]<.07: continue
  var phase=v.get_playback_position()
  var err=absf(wrapf(phase-ref,-Score.PERIOD*.5,Score.PERIOD*.5))
  worst=maxf(worst,err)
  count+=1
  if err>.08:
   errors+=1
   if errors<4: print("desync ",elapsed," ",j," ",phase," ",ref)
 active=maxi(n,active)
 if last!=int(elapsed/30.) or elapsed>=limit:
  print("elapsed ",int(elapsed)," wraps ",wraps," checks ",count," max skew ",worst," errors ",errors," peak streams ",active)
  last=int(elapsed/30.)
 if elapsed>=limit:
  s.silence()
  quit(int(errors>0))
 return false
