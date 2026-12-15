extends SceneTree
const Score=preload("res://score.gd")
const Sight=preload("res://sight.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func _initialize():
 run.call_deferred()

func regional_power(s):
 var power=0.
 for i in s.PURSUIT:
  if s.players[i].playing: power+=s.players[i].volume_linear**2
 return power

func run():
 var s=Score.new()
 root.add_child(s)
 for i in Score.PARTS.size():
  var part=s.stream(i)
  check(part and part.loop and absf(part.get_length()-Score.PERIOD)<.002,Score.PARTS[i]+" shares the downbeat")
 check(s.region(Vector2(-413,240))==s.CROWN and s.region(Vector2(413,-240))==s.CROWN,"Both capitals")
 check(s.region(Vector2(-410,-300))==s.ISLES and s.region(Vector2.ZERO)==s.VALE,"Eldergold and mainland")
 check(s.region(Vector2(-431,110))==s.SEA and s.region(Vector2(0,-46))==s.DEN,"Bridge and dragon den")
 var sight=Sight.new()
 var hero={id=3,t=0,k="king",p=Vector2.ZERO,role=3,hit=0.}
 var enemy={id=7,t=1,k="warrior",p=Vector2.RIGHT*3,hit=.1}
 var sim={clock=0.,winner=-1,u={3:hero,7:enemy,4:{id=4,t=1,hidden=true}}}
 var game={me=-1,sim=sim,lobby={staging=false},world={sight=sight},options=false,eagle=false,focus=Vector2.ZERO}
 check(s.activity(sim,sight,0,hero.p)==0.,"No cue from hidden damage or redacted opponents")
 sight.answers.clear()
 sight.observers.append(hero.p)
 sight.radii.append(18.*18.)
 sight.cells[Vector2i.ZERO]=[0]
 check(s.activity(sim,sight,0,hero.p)==2.,"Observed hero damage")
 s.update(game,3.,false)
 check(s.players[s.CROWN].playing,"Menu plays the castle theme")
 # The first scene timer can include the frame spent loading the score.
 # Wait for the audio driver itself, with a wall-clock bound for a stuck mix.
 var deadline=Time.get_ticks_msec()+2000
 while s.players[s.CROWN].get_playback_position()<.35 and Time.get_ticks_msec()<deadline:
  await process_frame
 check(s.players[s.CROWN].get_playback_position()>=.35,"Menu music advances before the match")
 game.me=3
 for i in 4:
  sim.clock+=.11
  s.update(game,.11,false)
 check(s.zone==s.CROWN,"Brief camera moves cannot switch the region")
 for i in 30:
  sim.clock+=.11
  s.update(game,.11,false)
 check(s.zone==s.VALE and not s.players[s.CROWN].playing,"King hears the surveyed field")
 check(s.players[s.PURSUIT].playing and s.players[s.SIEGE].playing,"Sustained combat brings in both layers")
 await create_timer(.15).timeout
 var bed=s.players[s.VALE].get_playback_position()
 var battle=s.players[s.SIEGE].get_playback_position()
 check(bed>.3,"Regional layer retains the menu playback position")
 check(absf(bed-battle)<.08,"Battle stays in time with the region (%.3f vs %.3f s)"%[battle,bed])
 enemy.hit=0.
 for i in 110:
  sim.clock+=.11
  s.update(game,.11,false)
 check(not s.players[s.PURSUIT].playing and not s.players[s.SIEGE].playing,"Release idle layers after combat")
 # Start a second crossing midway through the first. Multiple fading
 # voices should not make the region louder or leave a hole in the mix.
 s.zone=s.SEA
 s.mix_layers(.5/.42,1.)
 check(absf(regional_power(s)-1.)<.001 and absf(s.players[s.SEA].volume_linear-s.players[s.VALE].volume_linear)<.001,"Even power at the midpoint")
 s.zone=s.ISLES
 s.mix_layers(.8,1.)
 check(absf(regional_power(s)-1.)<.001,"Interrupted crossings preserve the regional level")
 s.mix_layers(3.,1.)
 check(s.anchor==s.ISLES and not s.players[s.SEA].playing and not s.players[s.VALE].playing,"Quiet travel retires both previous regions")
 for i in 120: s.mix_layers(1.,1.)
 check(s.anchor==s.STILLWATER and not s.players[s.ISLES].playing,"Long peaceful stays leave space for Stillwater")
 for i in 48: s.mix_layers(1.,1.)
 check(s.anchor==s.ISLES and not s.players[s.STILLWATER].playing,"The local melody returns after the interlude")
 s.settled=s.REST_AFTER
 s.mix_layers(7.,1.)
 s.pressure=6.
 s.mix_layers(3.,1.)
 check(s.anchor==s.ISLES and not s.players[s.STILLWATER].playing and s.players[s.PURSUIT].playing,"Combat interrupts Stillwater")
 s.pressure=0.
 s.mix_layers(3.,1.)
 s.settled=s.REST_AFTER
 s.mix_layers(7.,1.)
 s.zone=s.DEN
 s.mix_layers(3.,1.)
 for i in 120: s.mix_layers(1.,1.)
 check(s.anchor==s.DEN and not s.players[s.STILLWATER].playing,"Entering the den ends the interlude and keeps its theme")
 s.zone=s.ISLES
 s.mix_layers(3.,1.)
 # A late join must stay in movement two, including after the loop wraps.
 s.players[s.ISLES].seek(Score.PERIOD-.5)
 await create_timer(.15).timeout
 s.zone=s.CROWN
 s.mix_layers(.25,1.)
 await create_timer(.15).timeout
 var incoming=s.players[s.CROWN].get_playback_position()
 check(incoming>Score.PERIOD-1. and absf(incoming-s.players[s.ISLES].get_playback_position())<.08,"Late joins stay in the second movement")
 await create_timer(.6).timeout
 var wrapped=s.players[s.CROWN].get_playback_position()
 check(wrapped<1. and absf(wrapped-s.players[s.ISLES].get_playback_position())<.08,"Both regions wrap together")
 s.update(game,.1,true)
 check(s.anchor==-1 and not s.players[s.ISLES].playing and not s.players[s.CROWN].playing,"Master mute stops all music")
 s.level=0
 s.update(game,.1,false)
 check(s.anchor==-1,"Music off is independent of master mute")
 s.queue_free()
 # Let the audio driver retire the stopped playback instances.
 await create_timer(.25).timeout
 quit(int(failures>0))
