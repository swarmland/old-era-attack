extends Node
const Roster=preload("res://sim/roster.gd")

# 20 ms mono PCM packets fit within a single ENet datagram.
const RATE=16000
const SAMPLES=320
var comms
var game
var mic
var capture
var bus=""
var muted=false
var speakers={}
var heard={}
var budgets={}
var started=0.
var level=0.

func _ready():
 comms=get_parent()
 game=comms.game
 if game.dedicated:
  set_process(false)
  return
 mic=AudioStreamPlayer.new()
 capture=AudioEffectCapture.new()
 add_child(mic)
 mic.stream=AudioStreamMicrophone.new()

func shortcut():
 return "Shift + J" if game.player_role==Roster.KING else "J"

func start_mic():
 if game.mode=="solo":
  comms.inform("Voice available in multiplayer")
  return
 if muted:
  comms.inform("Voice off   ·   "+shortcut()+" to enable")
  return
 if bus.is_empty():
  var index=AudioServer.bus_count
  AudioServer.add_bus()
  bus="Team mic "+str(get_instance_id())
  AudioServer.set_bus_name(index,bus)
  AudioServer.set_bus_mute(index,true)
  AudioServer.add_bus_effect(index,capture)
  mic.bus=bus
 capture.clear_buffer()
 level=0.
 started=game.elapsed
 mic.play()

func stop_mic():
 if mic and mic.playing: mic.stop()

func reset():
 stop_mic()
 for player in speakers.values():
  player.stop()
  player.queue_free()
 speakers.clear()
 heard.clear()
 budgets.clear()

func _exit_tree():
 stop_mic()
 if not bus.is_empty(): AudioServer.remove_bus(AudioServer.get_bus_index(bus))

func toggle():
 muted=not muted
 if muted: reset()
 comms.inform("Voice off   ·   "+shortcut()+" to enable" if muted else "Team voice on   ·   Hold X")

func _process(_dt):
 if game.sound.muted or game.sim.winner>=0:
  for player in speakers.values(): player.stop()
 if not mic.playing: return
 if not Input.is_key_pressed(KEY_X) or not comms.active() or comms.busy():
  stop_mic()
  return
 process_capture()

func process_capture():
 var count=roundi(AudioServer.get_mix_rate()*.02)
 while capture.can_get_buffer(count):
  var frames=capture.get_buffer(count)
  var packet=PackedByteArray()
  packet.resize(SAMPLES*2)
  var peak=0.
  for i in SAMPLES:
   var frame=frames[i*count/SAMPLES]
   var sample=clampf((frame.x+frame.y)*.5,-1.,1.)
   peak=maxf(peak,absf(sample))
   packet.encode_s16(i*2,roundi(sample*32767))
  level=maxf(peak,level*.85)
  if peak<.001: continue
  started=game.elapsed
  if game.mode=="join": transmit.rpc_id(1,packet)
  else: relay(game.me,packet)

@rpc("any_peer","call_remote","unreliable",4)
func transmit(packet:PackedByteArray):
 var peer=multiplayer.get_remote_sender_id()
 if game.mode!="host" or not game.peers.has(peer): return
 var slot=game.peers[peer]
 # Allow short bursts when a frame delivers several packets together.
 var next=maxf(budgets.get(slot,0.),game.elapsed)
 if next>game.elapsed+.15: return
 budgets[slot]=next+.02
 relay(slot,packet)

func relay(slot,packet):
 if packet.size()!=SAMPLES*2 or game.sim.winner>=0: return
 if slot!=game.me and Roster.allies(slot,game.me): listen(slot,packet)
 for peer in game.peers:
  var target=game.peers[peer]
  if target!=slot and Roster.allies(slot,target): listen.rpc_id(peer,slot,packet)

@rpc("authority","call_remote","unreliable",4)
func listen(slot:int,packet:PackedByteArray):
 if muted or game.sound.muted or game.me<0 or game.sim.winner>=0: return
 if not speakers.has(slot):
  var player=AudioStreamPlayer.new()
  var stream=AudioStreamGenerator.new()
  stream.mix_rate=RATE
  stream.buffer_length=.15
  player.stream=stream
  add_child(player)
  speakers[slot]=player
 var speaker=speakers[slot]
 if not speaker.playing: speaker.play()
 var playback=speaker.get_stream_playback()
 if not playback or not playback.can_push_buffer(SAMPLES): return
 var frames=PackedVector2Array()
 frames.resize(SAMPLES)
 for i in SAMPLES: frames[i]=Vector2.ONE*(packet.decode_s16(i*2)/32768.)
 playback.push_buffer(frames)
 heard[slot]=game.elapsed+.35
