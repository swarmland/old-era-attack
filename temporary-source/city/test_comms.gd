extends SceneTree
var errors=0

func check(ok,msg):
 if ok: print("PASS ",msg)
 else:
  errors+=1
  push_error(msg)

func key(code,pressed=true,shift=false):
 var e=InputEventKey.new()
 e.keycode=code
 e.pressed=pressed
 e.shift_pressed=shift
 root.push_input(e)

func seat(slot):
 var branch=Node.new()
 root.add_child(branch,true)
 set_multiplayer(SceneMultiplayer.new(),branch.get_path())
 var g=load("res://main.tscn").instantiate()
 branch.add_child(g)
 g.pick=slot%4
 g.side=slot/4
 return g

func _initialize(): run.call_deferred()
func run():
 var host=seat(0)
 host.start("solo")
 var chat=host.comms
 key(KEY_ENTER)
 await process_frame
 check(chat.entry.has_focus(),"Chat opens")
 key(KEY_T)
 check(not host.roster and not host.wants_fire(),"Typing blocks commands")
 chat.entry.text="Meet at the shrine"
 key(KEY_ENTER)
 await process_frame
 check(not chat.busy() and chat.history.size()==1,"Team message submitted")
 key(KEY_ENTER,true,true)
 check(chat.everyone,"Shift Enter selects all")
 key(KEY_ESCAPE)
 await process_frame
 check(not chat.busy() and not host.options,"Escape cancels typing")
 key(KEY_C)
 var motion=InputEventMouseMotion.new()
 motion.relative=Vector2(120,0)
 root.push_input(motion)
 await process_frame
 check(chat.selected()==2,"Wheel points right")
 host.elapsed+=1
 key(KEY_C,false)
 check(chat.history.size()==2 and chat.history.back().text=="Defend!","Release sends call")
 key(KEY_C)
 key(KEY_C,false)
 check(chat.history.size()==2 and not chat.busy(),"Center cancels")
 host.reset()
 check(chat.history.is_empty(),"History cleared on leave")
 var net=ENetMultiplayerPeer.new()
 net.set_bind_ip("127.0.0.1")
 if net.create_server(host.PORT,7)!=OK:
  push_error("Local server failed")
  quit(1)
  return
 host.multiplayer.multiplayer_peer=net
 host.start("solo")
 host.mode="host"
 var ally=seat(1)
 var rival=seat(4)
 ally.start("join")
 rival.start("join")
 for i in 150:
  await process_frame
  if ally.me==1 and rival.me==4: break
 check(ally.me==1 and rival.me==4,"Local clients connected")
 if errors and ally.me<0:
  quit(1)
  return
 ally.comms.send("Team only",false)
 rival.comms.send("Hello",true)
 var packet=PackedByteArray()
 packet.resize(640)
 packet.encode_s16(0,100)
 ally.comms.voice.transmit.rpc_id(1,packet)
 chat.voice.relay(0,packet)
 for i in 10: await process_frame
 check(chat.history.size()==2 and ally.comms.history.size()==2,"Host and ally receive both messages")
 check(rival.comms.history.size()==1 and rival.comms.history[0].slot==4,"Opponent receives only all chat")
 check(chat.voice.heard.has(1) and ally.comms.voice.heard.has(0),"Two-way voice delivery")
 check(rival.comms.voice.heard.is_empty() and not ally.comms.voice.heard.has(1),"No opponent audio or self echo")
 # Substitute a game sound so this test never records from the microphone.
 var voice=ally.comms.voice
 voice.set_process(false)
 voice.mic.stream=ally.sound.samples[0]
 chat.voice.heard.clear()
 voice.start_mic()
 for i in 30:
  await process_frame
  voice.process_capture()
  if chat.voice.heard.has(1): break
 voice.stop_mic()
 check(chat.voice.heard.has(1),"Synthetic sound crosses the capture bus and network")
 chat.voice.toggle()
 chat.voice.relay(1,packet)
 check(chat.voice.heard.is_empty(),"Muted voice drops playback")
 ally.issue(ally.sim.Bots.RALLY,Vector2(-23,33))
 for i in 90:
  await process_frame
  if ally.sim.rallies[0].has(1) and rival.sim.clock>=host.sim.rallies[0][1].started: break
 check(ally.sim.rallies[0].get(1,{}).get("title","")=="Water camp","Ally sees the host-confirmed objective")
 check(rival.sim.rallies[0].is_empty() and rival.sim.rallies[1].is_empty(),"Enemy receives no rally markers")
 ally.reset()
 rival.reset()
 host.reset()
 await create_timer(.2).timeout
 quit(int(errors>0))
