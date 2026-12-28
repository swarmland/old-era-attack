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

func seat(slot,dedicated=false):
 var branch=Node.new()
 root.add_child(branch,true)
 set_multiplayer(SceneMultiplayer.new(),branch.get_path())
 var g=load("res://main.tscn").instantiate()
 g.dedicated=dedicated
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
 if ally.me<0 or rival.me<0:
  quit(1)
  return
 check(ally.seq>0 and ally.sim.humans.has(1) and rival.seq>0 and rival.sim.humans.has(4),"First playable frame includes the host state")
 check(ally.sim.u[4].get("hidden",false) and rival.sim.u[1].get("hidden",false),"Both teams receive masked opposing seats")
 check(not ally.sim.crowns[1].has("orders") and rival.sim.banks[0]==[0,0,0,0],"Opposing orders and funds stay on the host")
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
 var peer=ally.multiplayer.get_unique_id()
 var stream=host.streams[peer]
 var healthy_tick=rival.last_state_tick
 var delayed_tick=ally.last_state_tick
 # Simulate a suspended client. Keep polling the other independent ENet endpoints.
 multiplayer_poll=false
 for i in 240:
  host.multiplayer.poll()
  rival.multiplayer.poll()
  await process_frame
  if ally.stalled() and rival.last_state_tick>healthy_tick+8: break
 multiplayer_poll=true
 check(ally.stalled() and ally.last_state_tick==delayed_tick,"Stalled client warns and pauses input")
 check(stream.outstanding.size()==host.Replication.WINDOW,"Slow player has a bounded snapshot queue")
 check(rival.last_state_tick>healthy_tick+8,"Healthy player continues during peer stall")
 var resume_tick=host.seq
 for i in 150:
  await process_frame
  if ally.last_state_tick>resume_tick: break
 check(not ally.stalled() and ally.last_state_tick>resume_tick,"Client catches up after polling resumes")
 var original_race=host.sim.u[1].lineage
 ally.leave_match()
 for i in 150:
  await process_frame
  if not host.peers.has(peer) and ally.mode=="menu": break
 check(not host.streams.has(peer) and not host.sim.humans.has(1),"Disconnect releases seat and removes snapshot queue")
 check(ally.mode=="menu" and not host.seats.tickets.has(1),"Explicit leave immediately frees the seat")
 ally.choose_lineage((original_race+1)%3)
 ally.start("join")
 for i in 180:
  await process_frame
  if ally.me==1: break
 check(ally.me==1 and ally.sim.u[1].lineage==original_race and ally.sim.clock>0,"Rejoin restores the current player state")
 if ally.me==1:
  var rejoined=ally.multiplayer.get_unique_id()
  var credential=ally.retry.ticket
  var flow=host.streams[rejoined]
  # Advance the watchdog without sleeping nine real seconds.
  if flow.outstanding.is_empty(): host.send_state()
  flow.last_progress=host.elapsed-host.Replication.TIMEOUT_SECONDS-1.
  host.check_connections()
  check(not host.peers.has(rejoined) and not host.sim.humans.has(1),"Timeout returns the character to its bot")
  check(host.seats.check(1,"",host.elapsed)==host.Reconnect.RESERVED,"Dropped seat reserved for the original player")
  for i in 140:
   await process_frame
   if ally.mode=="connecting": break
  check(ally.mode=="connecting" and ally.me==-1 and ally.last_state_tick==-1,"Retry clears stale client data")
  for i in 360:
   await process_frame
   if ally.mode=="join": break
  check(ally.me==1 and ally.retry.ticket==credential and ally.sim.u[1].lineage==original_race,"Reconnect restores the same character without manual input")
  check(host.sim.humans.has(1) and not host.seats.deadlines.has(1) and ally.last_state_tick>0,"New connection starts from a fresh baseline")
 ally.reset()
 rival.reset()
 host.reset()
 await create_timer(.2).timeout
 await private_session(host,ally,rival)
 await create_timer(.2).timeout
 await server_session(ally,rival)
 quit(int(errors>0))

func server_session(ally,rival):
 var server=seat(0,true)
 check(server.mode=="host" and server.me==-1 and server.sim.humans.is_empty(),"Dedicated server leaves every seat available")
 check(not server.hud and not server.sound and not server.world and not server.comms.voice.mic,"Server skips world, HUD, audio and microphone")
 await create_timer(.15).timeout
 check(server.seq==0 and server.sim.clock==0.,"An empty server stays idle")
 ally.pick=0
 rival.side=0
 rival.pick=1
 ally.start("join",true,true)
 rival.start("join",true,true)
 for i in 200:
  await process_frame
  if ally.matcher.visible() and rival.matcher.visible(): break
 check(ally.matcher.visible() and rival.matcher.visible() and server.peers.is_empty(),"Browsing an idle server starts no simulation")
 rival.matcher.select(0)
 ally.confirm_seat(0)
 rival.confirm_seat(0)
 for i in 300:
  await process_frame
  if server.peers.size()==1 and (rival.matcher.lost or ally.matcher.lost): break
 var loser=rival if rival.matcher.lost else ally
 check(server.peers.size()==1 and loser.matcher.lost and not loser.matcher.pending,"Contested seat admits one player and keeps the other connected")
 loser.matcher.select(1)
 loser.confirm_seat(1)
 for i in 300:
  await process_frame
  if rival.me>=0 and ally.me>=0: break
 if rival.me==0:
  var temp=ally
  ally=rival
  rival=temp
 for i in 200:
  await process_frame
  if ally.seq>=3 and rival.seq>=3: break
 check(ally.me==0 and rival.me==1 and ally.seq>=3 and rival.seq>=3,"Two players receive dedicated server updates")
 if ally.me<0 or rival.me<0: return
 var peer=ally.multiplayer.get_unique_id()
 var start=ally.last_state_tick
 # Simulate a missing baseline. Only this connection should need a full state.
 ally.last_state_tick-=1
 ally.comms.send("Server relay",true)
 for i in 120:
  await process_frame
  if ally.last_state_tick>start and not rival.comms.history.is_empty(): break
 check(ally.last_state_tick>start and server.streams[peer].failures==0,"Client recovers after losing its baseline")
 check(not rival.comms.history.is_empty() and server.comms.history.is_empty(),"Server relays chat without local playback")
 var hero=server.sim.u[0]
 var helper=server.sim.u[1]
 rival.issue(rival.Cmd.EQUIP+1,Vector2.ZERO)
 for i in 180:
  await process_frame
  if rival.sim.u[1].weapon==1 and rival.sim.u[1].drawing==0: break
 check(helper.weapon==1 and rival.sim.u[1].weapon==1,"Dedicated server confirms rifle switch")
 rival.tap_fire=true
 for i in 180:
  await process_frame
  if rival.sim.u[1].ammo[1]<rival.FPS.CAPACITY[1]: break
 check(helper.ammo[1]==rival.FPS.CAPACITY[1]-1 and rival.sim.u[1].ammo==helper.ammo,"A short click consumes one cell on host and client")
 hero.p=Vector2(-46,0)
 helper.p=hero.p+Vector2.RIGHT
 server.sim.hurt(server.sim.u[4],hero,hero.cap)
 for i in 120:
  await process_frame
  if ally.sim.u[0].hp==0 and rival.sim.u[0].hp==0: break
 rival.issue(rival.Cmd.RESCUE,Vector2.ZERO)
 for i in 120:
  await process_frame
  if ally.sim.u[0].has("carrier") and rival.sim.u[0].has("carrier"): break
 check(hero.get("carrier")==1 and ally.sim.u[0].get("carrier")==1 and rival.sim.u[0].get("carrier")==1,"Dedicated pickup reaches both clients")
 helper.p=server.sim.Rescue.shrine(0)
 for i in 120:
  await process_frame
  if ally.sim.u[0].hp>0 and rival.sim.u[0].hp>0: break
 check(hero.hp==hero.cap and not ally.sim.u[0].has("carrier") and rival.sim.u[0].respawn==0,"Shrine delivery clears the rescue link over ENet")
 ally.reset()
 rival.reset()
 for i in 100:
  await process_frame
  if server.peers.is_empty(): break
 var paused=server.seq
 await create_timer(.15).timeout
 check(server.peers.is_empty() and server.seq==paused and paused>0,"Last disconnect pauses the simulation")
 server.elapsed+=server.EMPTY_RESET_SECONDS+1.
 await process_frame
 await process_frame
 check(server.seq==0 and server.sim.clock==0. and server.seats.tickets.is_empty(),"Abandoned match resets for the next group")
 server.multiplayer.multiplayer_peer.close()

func private_session(host,ally,rival):
 var net=ENetMultiplayerPeer.new()
 net.set_bind_ip("127.0.0.1")
 if net.create_server(host.PORT,7)!=OK:
  check(false,"Private loopback server")
  return
 host.multiplayer.multiplayer_peer=net
 host.start("solo")
 host.mode="host"
 host.open_lobby()
 host.lobby.endpoint="127.0.0.1"
 var invite=host.lobby.invite()
 ally.address.text=invite
 rival.address.text=invite.split("#")[0]+"#"+host.Lobby.random_key()
 ally.start("join")
 rival.start("join")
 for i in 300:
  await process_frame
  if ally.me==1 and rival.mode=="menu": break
 check(rival.mode=="menu" and rival.status.to_lower().contains("invite"),"Wrong password returns an invite error")
 check(host.peers.size()==1 and host.streams.size()==1 and not host.sim.humans.has(4),"Rejected peer gets no seat or stream")
 check(ally.me==1 and ally.lobby.staging and ally.address.text.is_empty(),"Invite admits friend and clears text field")
 check(host.sim.clock==0. and ally.sim.clock==0. and ally.sim.humans.size()==2,"Lobby shows roster without playing")
 check(not host.accepts_input(ally.multiplayer.get_unique_id(),ally.last_state_tick),"No commands while waiting")
 rival.address.text=invite
 rival.start("join",true,true)
 for i in 200:
  await process_frame
  if rival.matcher.visible(): break
 check(rival.matcher.selected==4 and host.peers.size()==1 and host.streams.size()==1,"Authenticated picker suggests the smaller team without claiming a seat")
 rival.confirm_seat(4)
 for i in 300:
  await process_frame
  if rival.me==4 and ally.sim.humans.has(4): break
 check(rival.me==4 and ally.sim.humans.has(4) and host.sim.clock==0.,"Both teams see late arrivals")
 var ticket=ally.retry.ticket
 host.disconnect_client(ally.multiplayer.get_unique_id())
 for i in 420:
  await process_frame
  if ally.mode=="join" and host.sim.humans.has(1) and ally.lobby.staging: break
 check(host.sim.humans.has(1) and ally.lobby.staging and ally.retry.ticket==ticket,"Private lobby reconnect preserves credentials and seat")
 host.launch_lobby()
 for i in 180:
  await process_frame
  if ally.sim.clock>0. and rival.sim.clock>0.: break
 check(ally.sim.clock>0. and rival.sim.clock>0. and not ally.lobby.staging and not rival.lobby.staging,"Host starts match for all players")
 ally.reset()
 rival.reset()
 host.reset()
 ally.address.text="127.0.0.1"
 rival.address.text="127.0.0.1"
