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

func click_action(game,id):
 for i in 8:
  await process_frame
  for button in game.hud.buttons:
   if button[1]!=id: continue
   var press=InputEventMouseButton.new()
   press.button_index=MOUSE_BUTTON_LEFT
   press.pressed=true
   press.position=button[0].get_center()
   game._unhandled_input(press)
   return
 check(false,"Missing network menu action %d"%id)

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
 key(KEY_TAB)
 check(chat.entry.has_focus() and not host.roster and not host.wants_fire(),"Tab preserves chat focus while typing")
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
 rival.choose_lineage(1)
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
 var start=rival.sim.u[4].p
 rival.issue(rival.Cmd.TRAIN_SKILL+1,start)
 rival.issue(1,start,PackedVector2Array([start+Vector2.LEFT,start+Vector2.UP]))
 for i in 100:
  await process_frame
  if host.sim.u[4].cd[1]>0 and rival.sim.u[4].cd[1]>0: break
 check(host.sim.u[4].lineage==1 and rival.sim.u[4].cd[1]>0,"Drawn Knife Motion crosses the network and returns a host cooldown")
 host.sim.reward(host.sim.u[4],300,100)
 rival.issue(rival.Cmd.TRAIN_SKILL,start)
 rival.issue(rival.Cmd.RELIC,start)
 rival.issue(rival.Cmd.FORGE,start)
 for i in 100:
  await process_frame
  if rival.sim.u[4].forged==1: break
 var built=rival.sim.u[4]
 check(built.ranks[0]==1 and built.points==0 and built.forged==1 and built.items==["Striders"],"Host confirms skill, purchase and forge")
 check(not ally.sim.u[4].has("ranks") and not ally.sim.u[4].has("forged"),"Build choices stay on the friendly stream")
 ally.comms.send("Team only",false)
 rival.comms.send("Hello",true)
 var packet=PackedByteArray()
 packet.resize(640)
 packet.encode_s16(0,100)
 # Voice uses unreliable packets. Exercise a short stream at the same
 # cadence as capture and wait for playback, independent of render FPS.
 for i in 5:
  ally.comms.voice.transmit.rpc_id(1,packet)
  chat.voice.relay(0,packet)
  await create_timer(.02).timeout
 var deadline=Time.get_ticks_msec()+1000
 while Time.get_ticks_msec()<deadline:
  await process_frame
  if chat.voice.heard.has(1) and ally.comms.voice.heard.has(0) and rival.comms.history.size()==1 and ally.comms.history.size()==2: break
 check(chat.history.size()==2 and ally.comms.history.size()==2,"Host and ally receive both messages")
 check(rival.comms.history.size()==1 and rival.comms.history[0].slot==4,"Opponent receives only all chat")
 check(chat.voice.heard.has(1),"Host plays ally audio")
 check(ally.comms.voice.heard.has(0),"Ally plays host audio")
 check(rival.comms.voice.heard.is_empty() and not ally.comms.voice.heard.has(1),"No opponent audio or self echo")
 # Substitute a game sound so this test never records from the microphone.
 var voice=ally.comms.voice
 voice.set_process(false)
 voice.mic.stream=ally.sound.samples["level"]
 chat.voice.heard.clear()
 voice.start_mic()
 for i in 30:
  await process_frame
  voice.process_capture()
  if chat.voice.heard.has(1): break
 voice.stop_mic()
 check(chat.voice.heard.has(1),"Game sound crosses the capture bus and network")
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
 await ballots(host,ally,rival)
 # A host can revoke one connection without affecting the opposing side.
 var departing=ally.multiplayer.get_unique_id()
 var before=rival.last_state_tick
 host.set_roster(true)
 await click_action(host,host.hud.LobbyHUD.REMOVE+1)
 check(host.remove_peer==departing and host.peers.has(departing),"Roster confirmation selects a connection without disconnecting it")
 await click_action(host,33)
 host.set_roster(false)
 check(not host.sim.humans.has(1) and not host.seats.tickets.has(1) and not host.streams.has(departing),"Removal immediately frees the seat, credential and stream")
 for i in 240:
  await process_frame
  if ally.mode=="menu" and rival.last_state_tick>before and host.closing.is_empty(): break
 check(ally.mode=="menu" and ally.status.contains("removed") and ally.retry.ticket.is_empty(),"Removed client gets a reason and does not reconnect")
 check(host.closing.is_empty() and rival.mode=="join" and rival.last_state_tick>before,"Unaffected client keeps playing through removal")
 host.set_options(true)
 await click_action(host,31)
 await click_action(host,33)
 for i in 240:
  await process_frame
  if host.mode=="menu" and rival.mode=="menu": break
 check(host.mode=="menu" and host.peers.is_empty() and host.closing.is_empty(),"Host finishes graceful shutdown")
 check(rival.mode=="menu" and rival.status.contains("closed") and rival.retry.until==0.,"Host shutdown skips retries for remaining clients")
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
 helper.gold=server.sim.Gear.PRICE[1]
 rival.issue(rival.Cmd.BUY_GUN+1,Vector2.ZERO)
 rival.issue(rival.Cmd.EQUIP+1,Vector2.ZERO)
 for i in 180:
  await process_frame
  if rival.sim.u[1].weapon==1 and rival.sim.u[1].drawing==0: break
 check(helper.weapon==1 and rival.sim.u[1].weapon==1,"Dedicated server confirms rifle switch")
 rival.tap_fire=true
 # Force the client's maximum catch-up burst before polling the server.
 rival.acc=rival.TICK_SECONDS*rival.MAX_CATCH_UP_TICKS
 for i in 180:
  await process_frame
  if rival.sim.u[1].ammo[1]<rival.FPS.CAPACITY[1]: break
 check(helper.ammo[1]==rival.FPS.CAPACITY[1]-1 and rival.sim.u[1].ammo==helper.ammo,"A short click during a catch-up frame consumes one cell on host and client")
 rival.issue(rival.Cmd.PRONE,Vector2.ZERO)
 for i in 90:
  await process_frame
  if rival.sim.u[1].crawl>.9: break
 check(helper.prone and rival.sim.u[1].crawl>.9,"Dedicated host confirms prone pose")
 rival.issue(rival.Cmd.PRONE,Vector2.ZERO)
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
 rival.issue(rival.Cmd.RECALL,Vector2.ZERO)
 var deadline=Time.get_ticks_msec()+6000
 while Time.get_ticks_msec()<deadline:
  await process_frame
  if ally.sim.u[0].hp>0 and rival.sim.u[0].hp>0: break
 check(hero.hp==hero.cap and not ally.sim.u[0].has("carrier") and rival.sim.u[0].respawn==0,"Recall delivery clears the rescue link over ENet")
 ballot_key(ally,KEY_F9)
 ballot_key(rival,KEY_F9)
 for i in 140:
  await process_frame
  if ally.votes.paused and rival.votes.paused: break
 check(server.votes.paused and ally.votes.paused and rival.votes.paused,"Dedicated pause counts only the two connected humans")
 server.votes.deadline=server.elapsed
 server.votes.update()
 check(server.votes.ending and server.votes.paused,"Pause cap starts the countdown without a resume vote")
 server.votes.deadline=server.elapsed
 server.votes.update()
 check(not server.votes.paused,"Pause cap returns the server to live play")
 ally.set_options(true)
 await click_action(ally,31)
 await click_action(ally,ally.hud.LobbyHUD.BREAK)
 for i in 120:
  await process_frame
  if ally.away_slot>=0 and not ally.leaving: break
 var old_ticket=ally.retry.ticket
 check(ally.away_slot==0 and server.seats.check(0,"",server.elapsed)==server.Reconnect.RESERVED,"Dedicated server protects a guest on break")
 ally.elapsed=ally.break_until+1.
 await process_frame
 await process_frame
 check(ally.mode=="menu" and ally.retry.ticket.is_empty() and ally.away_slot<0,"Expired break returns to the menu without credentials")
 check(server.seats.check(0,old_ticket,server.elapsed+server.Reconnect.BREAK_SECONDS+1.)==server.Reconnect.EXPIRED,"Expired guest ticket cannot reclaim a seat")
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
 await click_action(rival,rival.hud.LobbyHUD.PICK+7)
 await click_action(rival,rival.hud.LobbyHUD.RACE+7*4+2)
 await click_action(rival,rival.hud.LobbyHUD.CONFIRM+7)
 for i in 300:
  await process_frame
  if rival.me==7 and ally.sim.humans.has(7): break
 check(rival.me==7 and ally.sim.humans.has(7) and host.sim.clock==0.,"Both teams see late arrivals")
 check(host.sim.crowns[1].race==2 and rival.sim.crowns[1].race==2,"Picker race reaches both the host and joining King")
 await click_action(host,31)
 check(host.confirm_leave and host.peers.size()==2,"Closing a populated lobby requires confirmation")
 await click_action(host,32)
 await click_action(host,host.hud.LobbyHUD.REMOVE+1)
 check(host.remove_peer==ally.multiplayer.get_unique_id(),"Lobby selects the current guest connection")
 await click_action(host,32)
 check(host.remove_peer==0 and host.peers.size()==2,"Cancel keeps both guests in the lobby")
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
 await breaks(host,ally,rival)
 if rival.me==7:
  var worker=host.sim.u.values().filter(func(b):return b.k=="villager" and b.t==1)[0]
  rival.squad_ui.ids=PackedInt32Array([worker.id])
  rival._unit_command(rival.RTS.HOLD)
  for i in 180:
   await process_frame
   if rival.sim.u.has(worker.id) and rival.sim.u[worker.id].has("directive"): break
  check(worker.has("directive") and rival.sim.u[worker.id].has("directive"),"King order reaches host and returns on team stream")
  check(not ally.sim.u.get(worker.id,{}).has("directive"),"No enemy selection orders in stream")
 host.set_roster(true)
 await click_action(host,host.hud.LobbyHUD.REMOVE+7)
 rival.set_options(true)
 await click_action(rival,31)
 await click_action(rival,33)
 for i in 180:
  await process_frame
  if rival.mode=="menu" and not host.sim.humans.has(7): break
 check(host.remove_peer==0 and not host.seats.tickets.has(7),"Voluntary departure invalidates the pending removal")
 host.set_roster(false)
 rival.address.text=invite
 rival.start("join",true,true)
 for i in 180:
  await process_frame
  if rival.matcher.visible(): break
 check(rival.matcher.visible(),"A departing guest can browse again")
 # Cancel before the server reply is delivered. The request and release
 # share the reliable control channel, even with no local slot ID yet.
 rival.matcher.select(7)
 rival.confirm_seat(7)
 rival.leave_match()
 for i in 240:
  await process_frame
  if rival.mode=="menu" and host.waiting.is_empty(): break
 check(rival.mode=="menu" and not host.seats.tickets.has(7) and not host.sim.humans.has(7),"Canceling an in-flight seat claim leaves no ghost reservation")
 rival.address.text=invite
 rival.start("join",true,true)
 for i in 180:
  await process_frame
  if rival.matcher.visible(): break
 host.leave_match()
 for i in 240:
  await process_frame
  if host.mode=="menu" and ally.mode=="menu" and rival.mode=="menu": break
 check(ally.status.contains("closed") and rival.status.contains("closed") and host.mode=="menu","Host closure notifies seated guests and seat browsers")
 ally.address.text="127.0.0.1"
 rival.address.text="127.0.0.1"

func breaks(host,ally,rival):
 var slot=host.me
 var ticket=ally.retry.ticket
 var panel=host.hud.LobbyHUD
 var time=rival.sim.clock
 for player in [host,ally,rival]:
  player.set_options(true)
  await click_action(player,31)
  await click_action(player,panel.BREAK)
  for i in 120:
   await process_frame
   if player.away_slot>=0 and not player.leaving: break
  check(player.away_slot>=0 and player.me<0 and not host.sim.humans.has(player.away_slot),"Bot assumes disconnected role")
  if player==host:
   for i in 80:
    await process_frame
    if rival.sim.clock>time+.1: break
   check(rival.sim.clock>time and host.seats.check(slot,"",host.elapsed)==host.Reconnect.RESERVED,"Host can step away while guests play")
  elif player==ally:
   check(host.seats.check(1,"",host.elapsed+590.)==host.Reconnect.RESERVED and ally.multiplayer.multiplayer_peer is OfflineMultiplayerPeer,
    "Guest goes offline with a protected seat")
 time=host.sim.clock
 for i in 12: await process_frame
 check(host.peers.is_empty() and host.sim.clock==time,"Background host pauses when the last guest leaves")
 for guest in [ally,rival]:
  await click_action(guest,panel.RETURN)
  for i in 210:
   await process_frame
   if guest.mode=="join" and guest.sim.clock>time: break
  check(guest.me>=0 and guest.sim.clock>time and host.sim.humans.has(guest.me),"Private guest resumes with fresh state before host returns")
 check(ally.retry.ticket==ticket,"Break preserves guest credential")
 await click_action(host,panel.EXIT)
 await click_action(host,32)
 check(host.away_slot==slot,"Cancel shutdown keeps match online")
 await click_action(host,panel.RETURN)
 check(host.me==slot and host.sim.humans.has(slot) and not host.seats.deadlines.has(slot) and host.world.visible,"Host reclaims local role")

func ballot_key(player,code):
 var press=InputEventKey.new()
 press.keycode=code
 press.pressed=true
 player._unhandled_input(press)

func ballots(host,ally,rival):
 host.set_options(true)
 await click_action(host,host.votes.BUTTON)
 host.set_options(false)
 ballot_key(host,KEY_F9)
 for i in 120:
  await process_frame
  if ally.votes.yes: break
 check(ally.votes.yes==1 and not host.votes.paused,"Duplicate votes count once and bots do not vote")
 ballot_key(ally,KEY_F10)
 ballot_key(rival,KEY_F10)
 for i in 120:
  await process_frame
  if not host.votes.ballot_end and rival.votes.generation==host.votes.generation: break
 check(not host.votes.paused and not host.votes.ballot_end,"Majority can reject a pause")
 ballot_key(host,KEY_F9)
 ballot_key(rival,KEY_F9)
 for i in 120:
  await process_frame
  if ally.votes.paused and rival.votes.paused: break
 var frozen=host.sim.clock
 var old_tick=rival.last_state_tick
 var peer=rival.multiplayer.get_unique_id()
 check(host.votes.paused and ally.votes.paused and rival.votes.paused,"Majority freezes all three players")
 check(not host.accepts_input(peer,old_tick),"Server refuses input during pause")
 var ticket=ally.retry.ticket
 host.disconnect_client(ally.multiplayer.get_unique_id())
 for i in 180:
  await process_frame
  if ally.mode=="connecting" and rival.votes.held&2: break
 check(ally.mode=="connecting" and rival.votes.held&2,"Other players see the disconnected seat during pause")
 # Advance the outage clock three minutes while the other guest stays healthy.
 host.elapsed+=180.
 host.streams[peer].last_progress+=180.
 ally.elapsed+=180.
 var blank=ally.sim
 ally.connection_lost("Simulated failed retry")
 check(ally.sim==blank and ally.retry.until>ally.elapsed and ally.retry.ticket==ticket,"Long outage retains credentials without rebuilding the world")
 ally.retry.next_attempt=ally.elapsed
 for i in 400:
  await process_frame
  if ally.mode=="join" and rival.last_state_tick>old_tick: break
 check(ally.me==1 and ally.retry.ticket==ticket and ally.votes.paused,"Returning client installs paused match and original role")
 check(host.sim.clock==frozen and ally.sim.clock==frozen and not rival.stalled(),"Heartbeat keeps the frozen simulation connected")
 ballot_key(ally,KEY_F9)
 ballot_key(host,KEY_F9)
 for i in 140:
  await process_frame
  if rival.votes.ending: break
 check(rival.votes.ending and host.sim.clock==frozen,"Resume vote starts a synchronized countdown")
 host.votes.deadline=host.elapsed
 for i in 140:
  await process_frame
  if rival.sim.clock>frozen: break
 check(not rival.votes.paused and rival.sim.clock>frozen and not host.accepts_input(peer,old_tick),"Resume advances time and rejects stale input")
 ballot_key(host,KEY_F9)
 check(host.votes.ballot_end==0.,"Cooldown blocks an immediate repeat")
 host.votes.cooldown=0.
 ballot_key(host,KEY_F9)
 var epoch=host.votes.generation
 host.votes.ballot_end=host.elapsed
 host.votes.update()
 check(host.votes.generation>epoch and not host.votes.yes and not host.votes.paused,"Expired ballot clears earlier votes")
