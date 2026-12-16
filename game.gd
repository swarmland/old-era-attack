extends Node3D
const Roster=preload("res://roster.gd")
const Loadouts=preload("res://loadouts.gd")
const Cmd=preload("res://commands.gd")
const Reconnect=preload("res://reconnect.gd")
const Replication=preload("res://replication.gd")
const TeamView=preload("res://team_view.gd")
const StateStream=preload("res://state_stream.gd")
const EMPTY_RESET_SECONDS=Reconnect.BREAK_SECONDS
const TICK_SECONDS=1.0/20.0
const MAX_INPUT_AGE=int(Replication.WARN_SECONDS/TICK_SECONDS)
const TICKS_PER_SNAPSHOT=2
const MAX_CATCH_UP_TICKS=4
const FPS=preload("res://shooter.gd")
var tap_fire=false
var stroke=PackedVector2Array()
const Match = preload("res://match.gd")
var sim = Match.new()
var world
var sound
var hud
var dedicated=false
var bind_address="127.0.0.1"
var empty_since=-1.
var team_view=TeamView.new()
var outgoing=[StateStream.new(),StateStream.new()]
var comms=preload("res://comms.gd").new()
var me = -1
var pick = 0
var choices=PackedInt32Array()
var player_role:
 get: return Roster.role(me)
var last_hit=0
const RTS=preload("res://rts.gd")
var squad_ui=preload("res://rts_controls.gd").new()
var army=0
var side = 0
const Tutorial = preload("res://tutorial.gd")
var tutorial
var mode = "menu"
var status = ""
var peers = {}
var streams={}
var waiting={}
var seats=Reconnect.Seats.new()
var retry=Reconnect.Retry.new()
var votes=preload("res://match_pause.gd").new()
var away_slot=-1
var break_until=0.
const LEAVE_TIMEOUT=2.
var leaving=false
var leave_reason=""
var closing={}
var remove_peer=0
var quitting=false
var joining_slot=-1
var last_state_time=0.
var last_state_tick=-1
var yaw = 0.
var pitch = -.24
var focus = Vector2.ZERO
var zoom = 33.
const HERO_DISTANCE=16.
const HERO_ANGLE=deg_to_rad(37.)
var hero_distance=HERO_DISTANCE
var hero_zoom=HERO_DISTANCE
var following=true
var panning=false
var build_open=false
var eagle=false
var last_reward=-1.
var last_level=1
var level_flash=-10.
const GRAPHICS=["Potato","Balanced","High","Ultra"]
var graphics=3
var fast=false
var graphics_notice=0.
var original_msaa
var elapsed = 0.
var acc = 0.
var seq = 0
var pending = []
var address
const Lobby=preload("res://lobby.gd")
var lobby=Lobby.new()
const Matching=preload("res://matchmaking.gd")
var matcher=Matching.new()
var locked=true
var share_address
var next_roster=0.
var connecting = 0.
var last_target = Vector2.ZERO
var marker = 0.
var options=false
var confirm_leave=false
var roster=false
var placement=-1:
 set(value):
  placement=value
  if value>=0 and hud:
   hud.tools.page=hud.tools.CLOSED
   hud.city.opened=false
var dragging_map=false
var suppress_fire=false
const PORT = 28470

func _init():
 choices.resize(Roster.TEAM_SIZE)

func _ready():
 votes.name="MatchPause"
 add_child(votes)
 multiplayer.server_relay=false
 multiplayer.peer_connected.connect(peer_connected)
 multiplayer.connection_failed.connect(connection_lost.bind("Could not reach host"))
 multiplayer.server_disconnected.connect(connection_lost.bind("Host disconnected"))
 multiplayer.peer_disconnected.connect(drop)
 var args=OS.get_cmdline_user_args()
 if args.size()>0 and args[0]=="dedicated":
  dedicated=true
  if args.size()>1: bind_address=args[1]
  Engine.max_fps=30
 comms.name="Comms"
 if dedicated:
  add_child(comms)
  start_server()
  return
 get_tree().auto_accept_quit=false
 world=preload("res://world.gd").new()
 sound=preload("res://sound.gd").new()
 hud=preload("res://hud.gd").new()
 address=LineEdit.new()
 original_msaa=get_viewport().msaa_3d
 add_child(world)
 for i in GRAPHICS.size():
  if GRAPHICS[i].to_lower() in args or (i==0 and "fast" in args): graphics=i
 set_graphics(graphics)
 graphics_notice=0.
 add_child(sound)
 world.effects_ready.connect(play_battle)
 world.footstep.connect(sound.footstep)
 var layer = CanvasLayer.new()
 add_child(layer)
 hud.game=self
 layer.add_child(hud)
 hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 add_child(comms)
 hud.add_child(address)
 var entry=StyleBoxFlat.new()
 entry.bg_color=Color("24150e")
 entry.border_color=Color("95724d")
 entry.set_border_width_all(1)
 entry.content_margin_left=14
 address.add_theme_font_override("font",hud.body)
 address.add_theme_stylebox_override("normal",entry)
 address.add_theme_color_override("font_color",Color("fff3d9"))
 address.placeholder_text="Paste invite or enter host address"
 address.max_length=320
 address.text_changed.connect(func(value): address.secret=Lobby.is_invite(value))
 share_address=LineEdit.new()
 hud.add_child(share_address)
 share_address.add_theme_font_override("font",hud.body)
 share_address.add_theme_stylebox_override("normal",entry)
 share_address.add_theme_font_size_override("font_size",17)
 share_address.max_length=253
 share_address.placeholder_text="Reachable host address"
 share_address.hide()
 share_address.text_changed.connect(func(value):
  lobby.endpoint=value.strip_edges()
  lobby.feedback_until=0.)

 address.add_theme_font_size_override("font_size",18)
 address.text_submitted.connect(func(_value):
  if mode=="menu" and hud.lobby_mode==2: start("join",true,true))
 address.text="127.0.0.1"
 address.size=Vector2(440,40)
 if args.size()>=2 and args[0] in ["solo","host","join"] and args[1].is_valid_int():
  var slot=int(args[1])
  if not Roster.valid(slot):
   status="Invalid player slot"
   return
  pick=Roster.role(slot)
  side=Roster.team(slot)
  start(args[0])

func start_server():
 set_process_unhandled_input(false)
 var net=ENetMultiplayerPeer.new()
 if not bind_address.is_valid_ip_address():
  push_error("Pass a local IP address after dedicated")
  get_tree().quit(2)
  return
 net.set_bind_ip(bind_address)
 var error=net.create_server(PORT,Roster.SIZE+Matching.EXTRA_CONNECTIONS)
 if error!=OK:
  push_error("Cannot bind UDP %s:%d (%s)"%[bind_address,PORT,error_string(error)])
  get_tree().quit(1)
  return
 mode="host"
 multiplayer.multiplayer_peer=net
 sim.Bots.draft(sim,randi_range(0,sim.Bots.LINEUPS.size()-1))
 print("Old Era Attack dedicated UDP %s:%d, waiting for players"%[bind_address,PORT])

func peer_connected(peer):
 if mode!="host": return
 if leaving:
  multiplayer.multiplayer_peer.disconnect_peer(peer)
  return
 var nonce=Lobby.random_key()
 waiting[peer]={since=elapsed,nonce=nonce,browsing=false,refresh=0.,claim_at=0.}
 request_seat.rpc_id(peer,nonce)

@rpc("authority","call_remote","reliable")
func request_seat(nonce:String):
 if mode!="connecting" or leaving: return
 if matcher.requested and retry.ticket.is_empty():
  request_slot.rpc_id(1,Matching.BROWSE,0,Replication.VERSION,"",lobby.proof(nonce,Matching.BROWSE,0))
  return
 var slot=retry.slot if retry.slot>=0 else Roster.slot(side,pick)
 request_slot.rpc_id(1,slot,selection(),Replication.VERSION,retry.ticket,lobby.proof(nonce,slot,selection()))

func connection_lost(message:String):
 if mode not in ["join","connecting"]: return
 if leaving:
  _finish_leave()
  return
 if retry.ticket.is_empty() or sim.winner>=0:
  if matcher.visible() and elapsed>=matcher.deadline-1.: message="Seat selection expired. Find a seat again."
  reset(message)
  return
 retry.clear_connection(self)
 retry.schedule(elapsed)
 mode="connecting"
 status="Reconnecting"

func _take_break():
 if me<0 or lobby.staging or leaving or sim.winner>=0: return
 if mode=="host":
  Reconnect.park_host(self)
 elif mode=="join":
  leaving=true
  connecting=elapsed
  leave_reason="Seat hold unconfirmed. Join again."
  break_until=elapsed+Reconnect.BREAK_SECONDS
  _reserve_break.rpc_id(1)

@rpc("any_peer","reliable")
func _reserve_break():
 var peer=multiplayer.get_remote_sender_id()
 if mode!="host" or lobby.staging or not peers.has(peer): return
 drop(peer,Reconnect.BREAK_SECONDS)
 closing[peer]=elapsed+LEAVE_TIMEOUT
 _break_confirmed.rpc_id(peer)

@rpc("authority","reliable")
func _break_confirmed():
 if mode!="join" or not leaving or break_until<=0.: return
 away_slot=me
 _release_slot.rpc_id(1)

func _finish_leave():
 if quitting:
  multiplayer.multiplayer_peer.close()
  get_tree().quit()
 elif mode=="join" and away_slot>=0:
  var deadline=break_until
  retry.clear_connection(self)
  break_until=deadline
  away_slot=retry.slot
 else:
  reset(leave_reason)

func leave_match(ask=false):
 if leaving or dedicated: return
 if ask and mode=="host" and (not peers.is_empty() or not waiting.is_empty()):
  confirm_leave=true
  hud.buttons.clear()
  return
 leaving=true
 connecting=elapsed
 if mode=="host":
  multiplayer.multiplayer_peer.refuse_new_connections=true
  for peer in peers.keys()+waiting.keys(): _end_connection(peer,false)
  if closing.is_empty(): _finish_leave()
 elif mode in ["join","connecting"] and 1 in multiplayer.get_peers():
  # A claim can be accepted before its reply arrives. Release by peer even
  # when the local client is still showing the seat picker.
  _release_slot.rpc_id(1)
 else: _finish_leave()

# Revoke authority immediately, but leave the transport up briefly so the
# remote UI can distinguish a deliberate disconnect from packet loss.
func _end_connection(peer:int,removed:bool):
 if mode!="host" or (not peers.has(peer) and not waiting.has(peer)): return
 if peers.has(peer): seats.release(peers[peer])
 drop(peer)
 closing[peer]=elapsed+LEAVE_TIMEOUT
 _session_ended.rpc_id(peer,removed)

func confirm_removal():
 var peer=remove_peer
 remove_peer=0
 if mode!="host" or leaving or not peers.has(peer): return
 _end_connection(peer,true)

@rpc("authority","call_remote","reliable")
func _session_ended(removed:bool):
 if mode not in ["join","connecting"] or leaving: return
 leaving=true
 connecting=elapsed
 leave_reason="The host removed you from the session." if removed else "The host closed the session."
 retry=Reconnect.Retry.new()
 _release_slot.rpc_id(1)

@rpc("any_peer","reliable")
func _release_slot():
 var peer=multiplayer.get_remote_sender_id()
 if mode!="host": return
 if peers.has(peer): seats.release(peers[peer])
 elif not closing.has(peer) and not waiting.has(peer): return
 disconnect_client(peer)

func drop(peer,hold_seconds=Reconnect.HOLD_SECONDS):
 closing.erase(peer)
 if remove_peer==peer: remove_peer=0
 waiting.erase(peer)
 streams.erase(peer)
 if peers.has(peer):
  var slot=peers[peer]
  votes.forget(slot)
  seats.hold(slot,elapsed,hold_seconds)
  sim.Bots.handoff(sim,slot,false)
  comms.deadlines.erase(slot)
  comms.voice.budgets.erase(slot)
  peers.erase(peer)
  if peers.is_empty():
   pending.clear()
   outgoing=[StateStream.new(),StateStream.new()]
   if dedicated: empty_since=elapsed

func look_at_map(p):
 focus=p.clamp(-sim.Vale.LIMIT,sim.Vale.LIMIT)
 following=false

func _notification(what):
 if what==NOTIFICATION_WM_CLOSE_REQUEST and not dedicated and is_node_ready():
  quitting=true
  leave_match()
 elif what==NOTIFICATION_APPLICATION_FOCUS_OUT and not dedicated:
  # The release can be delivered to another window during an app switch.
  _cancel_pointer_gestures()
  suppress_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
 elif what==NOTIFICATION_APPLICATION_FOCUS_IN and not dedicated:
  suppress_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

func _cancel_pointer_gestures():
 tap_fire=false
 squad_ui.drag=false
 panning=false
 dragging_map=false
 stroke.clear()

func set_eagle(open):
 eagle=open
 world.eagle=open
 _cancel_pointer_gestures()
 suppress_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
 focus=sim.u[me].p
 following=false
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if open or eagle else Input.MOUSE_MODE_CAPTURED

func set_build(open):
 build_open=open
 _cancel_pointer_gestures()
 if player_role==Roster.SHOOTER:
  if open: hud.armory_slot=sim.u[me].weapon
  suppress_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if open or eagle else Input.MOUSE_MODE_CAPTURED

func set_map(open):
 if open:
  hud.tools.page=hud.tools.CLOSED
  hud.city.opened=false
 _cancel_pointer_gestures()
 build_open=false
 if tutorial: tutorial.map_changed(open,false)
 if not open or placement!=Cmd.SAIL: placement=-1
 if not open:
  hud.atlas.filter_index=-1
  hud.atlas.pinned_id=-1
 hud.atlas.expanded=open
 if not open: hud.atlas.water_view=false
 hud.atlas.layout()
 if me>=0 and Roster.mouse_look(player_role):
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if open or eagle else Input.MOUSE_MODE_CAPTURED
  suppress_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

func toggle_water():
 placement=-1
 var active=hud.atlas.expanded and hud.atlas.water_view
 set_map(true)
 hud.atlas.water_view=not active
 if tutorial: tutorial.map_changed(true,hud.atlas.water_view)

func set_roster(open):
 remove_peer=0
 build_open=false
 _cancel_pointer_gestures()
 if open and hud.atlas.expanded: set_map(false)
 roster=open
 hud.buttons.clear()
 if me>=0 and Roster.mouse_look(player_role):
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if open or eagle else Input.MOUSE_MODE_CAPTURED
  suppress_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

func set_options(open):
 build_open=false
 _cancel_pointer_gestures()
 options=open
 confirm_leave=false
 hud.buttons.clear()
 if open:
  roster=false
  placement=-1
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 elif me>=0 and Roster.mouse_look(player_role):
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if eagle else Input.MOUSE_MODE_CAPTURED
  suppress_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

func reset(msg=""):
 votes.reset()
 away_slot=-1
 break_until=0.
 world.show()
 eagle=false
 if world: world.eagle=false
 marker=0.
 last_target=Vector2.ZERO
 comms.reset()
 tutorial=null
 set_options(false)
 roster=false
 set_map(false)
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 mode="menu"
 hud.customizing=false
 multiplayer.multiplayer_peer.close()
 multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
 peers.clear()
 waiting.clear()
 lobby=Lobby.new()
 matcher=Matching.new()
 share_address.hide()
 share_address.clear()
 streams.clear()
 seats=Reconnect.Seats.new()
 retry=Reconnect.Retry.new()
 leaving=false
 leave_reason=""
 closing.clear()
 remove_peer=0
 outgoing=[StateStream.new(),StateStream.new()]
 joining_slot=-1
 last_state_time=0.
 last_state_tick=-1
 sim=Match.new()
 me=-1
 status=msg
 pending.clear()
 seq=0
 acc=0
 for n in world.models.values(): n.queue_free()
 world.models.clear()
 world.scouting.reset()

func selection():
 return choices[pick]

func choose_lineage(choice:int):
 if choice>=0 and choice<Loadouts.count(pick): choices[pick]=choice

func open_lobby():
 lobby.create(locked)
 share_address.text=lobby.endpoint
 share_address.show()
 next_roster=elapsed

func copy_invite():
 if mode!="host" or dedicated: return
 var text=lobby.invite()
 lobby.feedback_until=elapsed+3.
 if text.is_empty():
  lobby.feedback="Check address"
 elif DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
  DisplayServer.clipboard_set(text)
  lobby.feedback="Invite copied"
 else: lobby.feedback="Clipboard unavailable"

func launch_lobby():
 if mode!="host" or not lobby.staging: return
 lobby.staging=false
 share_address.hide()
 hud.buttons.clear()
 acc=0.
 if Roster.mouse_look(player_role):
  Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
  suppress_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

func start(kind,randomize_bots=true,stage=false):
 if kind=="join" and retry.ticket.is_empty() and not lobby.parse(address.text):
  status="Check your invite or host address"
  return
 address.release_focus()
 status=""
 if kind!="join": lobby=Lobby.new()
 if kind!="solo":
  var net = ENetMultiplayerPeer.new()
  var err = net.create_server(PORT,Roster.SIZE-1+Matching.EXTRA_CONNECTIONS) if kind=="host" else net.create_client(lobby.endpoint,PORT)
  if err!=OK:
   status="Unable to open network connection"
   return
  multiplayer.multiplayer_peer=net
  if kind=="join":
   matcher.requested=stage and retry.ticket.is_empty()
   mode="connecting"
   connecting=elapsed
   status="Connecting  ·  Esc to cancel"
   return
 if kind=="host" and stage: open_lobby()
 mode=kind
 if randomize_bots: sim.Bots.draft(sim,randi_range(0,sim.Bots.LINEUPS.size()-1))
 var slot=Roster.slot(side,pick)
 if not Loadouts.take_seat(sim,slot,selection()):
  reset("Invalid team or lineage")
  return
 if pick==Roster.KING:
  sim.crowns[1-side].race=(selection()+1)%Loadouts.count(pick)
 begin(slot)

func start_tutorial():
 start("solo")
 tutorial=Tutorial.new(sim.u[me].p)

func tutorial_paused():
 return tutorial!=null and tutorial.paused()

func begin(slot):
 world.damage=preload("res://damage_motion.gd").new()
 sound.reset()
 sound.cue("start")
 army=0
 squad_ui.clear()
 squad_ui.groups.clear()
 squad_ui.last_worker=-1
 hud.tools.page=hud.tools.CLOSED
 hud.city.opened=false
 hud.city.last_id=-1
 me=slot
 last_hit=0
 focus=sim.u[slot].p
 yaw=-PI/2 if Roster.team(slot)==0 else PI/2
 pitch=-.06 if player_role==Roster.SHOOTER else -.26
 hero_distance=HERO_DISTANCE
 hero_zoom=HERO_DISTANCE
 eagle=false
 if world: world.eagle=false
 following=true
 last_reward=-1.
 last_level=sim.u[slot].level
 level_flash=-10.
 if not lobby.staging and Roster.mouse_look(player_role): Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
 print("Old Era Attack ",mode," slot ",slot)

@rpc("any_peer","reliable")
func request_slot(slot:int,choice:int,version:int=0,ticket:String="",response:String=""):
 if mode!="host": return
 var peer = multiplayer.get_remote_sender_id()
 if not waiting.has(peer) or peers.has(peer): return
 if version!=Replication.VERSION:
  accept_slot.rpc_id(peer,-2)
  return
 var nonce=waiting[peer].nonce
 waiting[peer].nonce=""
 if nonce.is_empty() or not lobby.accepts(nonce,slot,choice,response):
  accept_slot.rpc_id(peer,Lobby.DENIED)
  return
 if slot==Matching.BROWSE and ticket.is_empty():
  waiting[peer].browsing=true
  waiting[peer].since=elapsed
  send_board(peer)
  return
 admit_peer(peer,slot,choice,ticket)

func send_board(peer,rejected=false):
 var entry=waiting[peer]
 if sim.winner>=0:
  entry.browsing=false
  accept_slot.rpc_id(peer,Matching.FINISHED)
  return
 entry.refresh=elapsed+1.
 var remaining=ceili(Matching.BROWSE_SECONDS-(elapsed-entry.since))
 seat_board.rpc_id(peer,Matching.board(sim,seats,elapsed),not lobby.staging,remaining,rejected)

@rpc("authority","call_remote","reliable",2)
func seat_board(states:PackedInt32Array,live:bool,remaining:int,rejected:bool):
 if leaving or mode!="connecting" or not matcher.requested or joining_slot>=0 or not Matching.valid(states): return
 connecting=elapsed
 matcher.deadline=elapsed+remaining
 matcher.live=live
 if rejected:
  matcher.pending=false
  matcher.selected=-1
  matcher.lost=true
 matcher.update(states,side,pick,choices)

func confirm_seat(id):
 if mode!="connecting" or matcher.pending or id!=matcher.selected or not Matching.available(matcher.states,id): return
 matcher.pending=true
 claim_slot.rpc_id(1,id,choices[Roster.role(id)],matcher.states[id])

@rpc("any_peer","reliable")
func claim_slot(slot:int,choice:int,expected:int):
 if mode!="host": return
 var peer=multiplayer.get_remote_sender_id()
 if not waiting.has(peer) or not waiting[peer].browsing: return
 var entry=waiting[peer]
 if elapsed-entry.since>=Matching.BROWSE_SECONDS: return
 if entry.claim_at>elapsed+.6:
  entry.rejected=true
  return
 entry.claim_at=maxf(entry.claim_at,elapsed)+.2
 var states=Matching.board(sim,seats,elapsed)
 if not Matching.available(states,slot) or states[slot]!=expected or sim.winner>=0:
  send_board(peer,true)
  return
 admit_peer(peer,slot,choice,"")

func admit_peer(peer,slot,choice,ticket):
 if not Roster.valid(slot):
  accept_slot.rpc_id(peer,-1)
  return
 var admission=seats.check(slot,ticket,elapsed)
 if admission<0:
  accept_slot.rpc_id(peer,admission)
  return
 if not Loadouts.take_seat(sim,slot,choice):
  accept_slot.rpc_id(peer,-1)
  return
 waiting.erase(peer)
 streams[peer]=Replication.new(elapsed)
 peers[peer]=slot
 empty_since=-1.
 print("Human players ",sim.humans.size())
 accept_slot.rpc_id(peer,slot,seats.admit(slot))

# Keep admission and snapshots on the same ordered channel.
@rpc("authority","call_remote","reliable",2)
func accept_slot(slot:int,ticket:String=""):
 if mode!="connecting" or leaving: return
 if slot==Reconnect.STILL_CONNECTED and not retry.ticket.is_empty():
  connection_lost("Previous session is closing")
  return
 if not Roster.valid(slot):
  match slot:
   Matching.FINISHED: reset("This match has ended.")
   Lobby.DENIED: reset("Invite required or expired. Ask the host.")
   -2: reset("Different build. Update both games.")
   Reconnect.RESERVED: reset("Seat held for a reconnecting player.")
   Reconnect.EXPIRED: reset("Previous session ended. Join a new match.")
   _: reset("Role occupied. Pick another team or role.")
  return
 if ticket.length()!=Reconnect.TOKEN_BYTES*2 or (retry.slot>=0 and slot!=retry.slot):
  reset("Could not verify seat assignment.")
  return
 if matcher.visible():
  side=Roster.team(slot)
  pick=Roster.role(slot)
  matcher=Matching.new()
 retry.slot=slot
 retry.ticket=ticket
 joining_slot=slot

@rpc("any_peer","call_remote","unreliable_ordered",1)
func controls(tick:int,move:Vector2,aim:Vector3,fire:bool,stance:int):
 var peer = multiplayer.get_remote_sender_id()
 if not accepts_input(peer,tick): return
 var slot=peers[peer]
 if streams[peer].allow_controls(Roster.role(slot),move,aim,elapsed): apply_controls(slot,move,aim,fire,stance)

# Delayed input must not reactivate movement after a connection stall.
func accepts_input(peer:int,tick:int) -> bool:
 return mode=="host" and not lobby.staging and not votes.paused and tick>=votes.input_floor \
  and streams.has(peer) and streams[peer].accepts_input(tick,seq,MAX_INPUT_AGE)

func apply_controls(slot,move,aim,fire,stance=0):
 if not move.is_finite() or not aim.is_finite(): return
 var a = sim.u[slot]
 if a.role==Roster.SHOOTER: a.stance=stance if stance in [FPS.CROUCH,FPS.RUN] else 0
 a.move=move.limit_length()
 a.aim=aim.normalized()
 a.fire=fire
 a.stamp=sim.clock

@rpc("any_peer","reliable")
func act(tick:int,i:int,p:Vector2,path:PackedVector2Array):
 var peer = multiplayer.get_remote_sender_id()
 if not accepts_input(peer,tick): return
 var slot=peers[peer]
 if streams[peer].allow_action(Roster.role(slot),i,p,elapsed): local_command(slot,i,p,path)

@rpc("any_peer","reliable")
func _squad(tick:int,ids:PackedInt32Array,verb:int,p:Vector2,target:int,index:int):
 var peer=multiplayer.get_remote_sender_id()
 if not accepts_input(peer,tick): return
 var slot=peers[peer]
 if streams[peer].allow_action(Roster.role(slot),Cmd.SQUAD,p,elapsed): _local_units(slot,ids,verb,p,target,index)

func _local_units(slot,ids,verb,p,target,index):
 var first=sim.effects.size()
 var accepted=RTS.order(sim,slot,ids,verb,p,target,index)
 if not dedicated and away_slot<0: queue_effects(first)
 return accepted

func _unit_command(verb,p=Vector2.ZERO,target=-1,index=-1):
 if votes.paused or tutorial_paused() or stalled() or leaving or player_role!=Roster.KING: return
 p=sim.clamp_map(p)
 if mode=="join": _squad.rpc_id(1,last_state_tick,squad_ui.ids,verb,p,target,index)
 else:
  if not _local_units(me,squad_ui.ids,verb,p,target,index): return
  if tutorial:
   var action={RTS.AUTO:Cmd.AUTO_GATHER,RTS.MOVE:Cmd.ADVANCE,RTS.MARCH:Cmd.ADVANCE,RTS.WORK:Cmd.GATHER}.get(verb,-1)
   if action>=0:
    tutorial.command(sim,sim.u[me],action,p,[],0.,true)
    focus_lesson()
 if verb not in [RTS.AUTO,RTS.HOLD,RTS.TRAIN]:
  last_target=p
  marker=.7
 return true

func local_command(id,i,p,path=PackedVector2Array()):
 var first=sim.effects.size()
 var accepted=sim.command(id,i,p,path)
 # Dedicated hosts drain all effects at the next tick. Player hosts must
 # preserve them before the renderer consumes the current frame.
 if not dedicated and away_slot<0: queue_effects(first)
 return accepted

func queue_effects(first:int):
 if mode=="host" and not peers.is_empty() and first<sim.effects.size():
  var remaining=Replication.MAX_EFFECTS-pending.size()
  if remaining>0: pending.append_array(sim.effects.slice(first,first+remaining))

@rpc("authority","call_remote","reliable",2)
func snapshot(tick:int,base:int,data:PackedByteArray,length:int,orders:Dictionary,holds:int,pause_state:PackedInt32Array):
 # A live game uses -1. In the waiting room only the reserved seat bits are public.
 var staging=holds>=0
 var slot=joining_slot if mode=="connecting" else me
 if leaving or mode not in ["connecting","join"] or not Roster.valid(slot) or tick<=last_state_tick: return
 if not StateStream.install(sim,slot,last_state_tick,[base,data,length],orders):
  received_state.rpc_id(1,tick,false)
  return
 last_state_time=elapsed
 last_state_tick=tick
 if lobby.staging and not staging and me>=0 and Roster.mouse_look(player_role):
  Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
  suppress_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
 lobby.staging=staging
 lobby.held_mask=maxi(0,holds)
 votes.install(pause_state)
 if mode=="connecting":
  joining_slot=-1
  retry.connected()
  if not lobby.key.is_empty(): address.clear()
  address.secret=false
  mode="join"
  begin(slot)
 seq+=1
 received_state.rpc_id(1,tick,true)

@rpc("any_peer","call_remote","reliable",2)
func received_state(tick:int,installed:bool):
 var peer=multiplayer.get_remote_sender_id()
 if mode!="host" or not streams.has(peer): return
 var stream=streams[peer]
 stream.acknowledge(tick,elapsed,installed)
 if stream.failures>=3: disconnect_client(peer)

func send_state():
 var views=[null,null]
 var pause_state=votes.state()
 for peer in streams:
  var stream=streams[peer]
  if not stream.available(): continue
  var team=Roster.team(peers[peer])
  var channel=outgoing[team]
  if views[team]==null:
   views[team]=team_view.build(sim,team,pending)
   channel.advance(views[team],views[team].effects,seq)
  var view=views[team]
  var frame=channel.frame(view,view.effects,-1 if stream.force_full else stream.latest_tick)
  snapshot.rpc_id(peer,seq,frame[0],frame[1],frame[2],sim.rallies[team],lobby.held_mask if lobby.staging else -1,pause_state)
  stream.sent(seq,elapsed,sim.winner>=0)
 pending.clear()

func stalled() -> bool:
 return mode=="join" and sim.winner<0 and elapsed-last_state_time>Replication.WARN_SECONDS

func check_connections():
 if mode=="host":
  for peer in closing.keys():
   if elapsed>=closing[peer]: disconnect_client(peer)
 if leaving:
  if (mode=="host" and closing.is_empty()) or elapsed-connecting>=LEAVE_TIMEOUT: _finish_leave()
 elif mode=="connecting" and retry.until>0.:
  retry.poll(self)
 elif mode=="connecting" and elapsed-connecting>Replication.TIMEOUT_SECONDS:
  connection_lost("Connection timed out")
 elif stalled() and elapsed-last_state_time>Replication.TIMEOUT_SECONDS:
  connection_lost("Host stopped responding")
 elif mode=="host":
  for peer in waiting.keys():
   var entry=waiting[peer]
   if elapsed-entry.since>=(Matching.BROWSE_SECONDS if entry.browsing else Replication.TIMEOUT_SECONDS):
    disconnect_client(peer)
   elif entry.browsing and elapsed>=entry.refresh:
    send_board(peer,entry.get("rejected",false))
    entry.rejected=false
  for peer in streams.keys():
   if streams[peer].expired(elapsed): disconnect_client(peer)

func disconnect_client(peer):
 drop(peer)
 multiplayer.multiplayer_peer.disconnect_peer(peer)

func input_dir():
 if comms.busy() or options or roster or hud.atlas.expanded: return Vector2.ZERO
 return Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).limit_length()

func aim_point():
 var a = sim.u[me]
 if eagle: return world.point(get_viewport().get_mouse_position())
 if a.role==Roster.SHOOTER:
  var forward = Vector2(-sin(yaw),-cos(yaw))
  return a.p+forward*clampf(FPS.eye(a)/maxf(.01,-tan(pitch)),0,18)
 var cursor=get_viewport().get_mouse_position()
 var spring=hud.atlas.spring_at(cursor)
 if spring: return spring.p
 if hud.atlas.bounds.has_point(cursor): return sim.clamp_map(hud.atlas.unproject(cursor))
 return world.point(cursor)

func issue(i,p=aim_point(),path=PackedVector2Array()):
 if votes.paused or tutorial_paused() or stalled() or leaving: return
 if me>=0 and i>=Cmd.POWER and i<=Cmd.BLAST and Match.Tonics.unlocked(sim.u[me]):
  i=Cmd.EMBER_TONIC+i-Cmd.POWER
 if tutorial:
  var a=sim.u[me]
  var cd=a.cd.duplicate()
  var call_ready=a.call_ready
  var accepted=local_command(me,i,p,path)
  var old_step=tutorial.step
  tutorial.command(sim,a,i,p,cd,call_ready,accepted)
  if tutorial.step!=old_step: focus_lesson()
 elif mode=="join": act.rpc_id(1,last_state_tick,i,p,path)
 else: local_command(me,i,p,path)
 if Cmd.shows_target(i,player_role==Roster.KING):
  last_target=p
  marker=.7

func rally_at(cursor):
 var spring=hud.atlas.spring_at(cursor)
 if spring: issue(Cmd.RALLY,spring.p)
 elif hud.atlas.bounds.has_point(cursor):
  issue(Cmd.RALLY,hud.atlas.unproject(cursor))

func set_graphics(level):
 graphics=clampi(level,0,3)
 fast=graphics==0
 get_viewport().msaa_3d=original_msaa if graphics>=2 else Viewport.MSAA_DISABLED
 get_viewport().scaling_3d_scale=[.60,.82,1.,1.][graphics]
 world.quality(graphics)
 graphics_notice=elapsed+2.

func toggle_graphics():
 set_graphics((graphics+1)%GRAPHICS.size())

# Resolve a click on a visible figure to its feet. Only the destination
# crosses the network. The simulation validates visibility and target locks.
func hero_destination(pixel:Vector2) -> Vector2:
 var ground=world.point(pixel)
 var point=ground
 var best=INF
 var cam=world.cam
 for b in sim.u.values():
  if b.t==side or not sim.active(b) or sim.solid(b): continue
  if b.p.distance_squared_to(ground)>100. or not world.sight.detects(b): continue
  var model=world.models.get(b.id)
  if not model or not model.visible or cam.is_position_behind(model.position): continue
  var base=model.position
  var height=2.6 if b.id<Roster.SIZE else 1.65
  var feet=cam.unproject_position(base)
  var top=cam.unproject_position(base+Vector3.UP*height)
  var nearest=Geometry2D.get_closest_point_to_segment(pixel,feet,top)
  var distance=nearest.distance_squared_to(pixel)
  var radius=feet.distance_to(cam.unproject_position(base+Vector3.RIGHT*b.r))
  if distance<best and distance<=radius*radius:
   best=distance
   point=b.p
 return point

func field_click(e:InputEventMouseButton) -> bool:
 if player_role==Roster.KING:
  if e.button_index==2 and hud.tools.page!=hud.tools.CLOSED:
   hud.tools.page=hud.tools.CLOSED
   return true
  if e.button_index==2 and placement>=0:
   placement=-1
   return true
  if not tutorial and hud.city.contains(hud,e.position):
   if e.button_index==1: hud.city.click(hud,e.position)
   return true
  if e.button_index==1 and hud.focused() and hud.Field.Command.click(hud,e):
   hud.tools.page=hud.tools.CLOSED
   return true
  if e.button_index==1 and hud.sidebar_click(e.position,player_role): return true
  if hud.king_panel_at(e.position): return true
  hud.tools.page=hud.tools.CLOSED
  var p=world.point(e.position)
  var pin=hud.pinned_resource(e.position)
  if pin and placement==Cmd.GATHER: p=pin.p
  if placement>=0 and e.button_index==1:
   squad_ui.place(self,p)
   return true
  if e.button_index==2:
   if pin and squad_ui.worker(self): squad_ui.context(self,pin.p)
   elif squad_ui.ids.size(): squad_ui.context(self,p,e.shift_pressed)
   elif pin: issue(Cmd.GATHER_ONE,pin.p)
   else: issue(Cmd.march(army,e.shift_pressed),p)
   return true
  if e.button_index==1:
   squad_ui.pick(self,e)
   return true
  return false
 if hud.action_bounds().has_point(e.position):
  if e.button_index==1 and Roster.click_hero(player_role):
   for slot in 4:
    if hud.skill_box(slot).has_point(e.position) and Match.Progress.can_train(sim.u[me],slot):
     issue(Cmd.TRAIN_SKILL+slot)
     return true
  if e.button_index==1 and hud.layout_button().has_point(e.position): hud.compact=not hud.compact
  return true
 if e.button_index==1 and hud.sidebar_click(e.position,player_role): return true
 if placement>=0 and e.button_index in [1,2]:
  if e.button_index==1: issue(placement,world.point(e.position))
  placement=-1
  return true
 return false

func focus_lesson():
 if tutorial.step==Tutorial.SPECIAL and player_role==Roster.KING:
  var field=tutorial.farm(sim,side)
  if field: focus=field.p

func tutorial_input(e):
 if options or roster or sim.winner>=0: return false
 if comms.inspecting:
  if e is InputEventMouseMotion: tutorial.inspect(hud,e.position)
  if e is InputEventKey and e.keycode==KEY_ESCAPE: tutorial.inspected=false
  if e is InputEventKey and e.keycode==KEY_F1 and not e.pressed and tutorial.step==Tutorial.INSPECT and tutorial.inspected:
   tutorial.step=Tutorial.MOVE
  return false
 if comms.busy(): return false
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_H or (tutorial.step==Tutorial.DONE and e.keycode in [KEY_ENTER,KEY_KP_ENTER]):
   tutorial=null
   if hud.atlas.expanded: set_map(false)
   return true
  if e.keycode==KEY_N and tutorial.step<Tutorial.DONE:
   tutorial.skipped+=1
   if tutorial.step<=Tutorial.WATER: tutorial.step=Tutorial.INSPECT
   else: tutorial.step+=1
   if hud.atlas.expanded: set_map(false)
   focus_lesson()
   return true
  if e.keycode==KEY_SPACE and tutorial.step==Tutorial.SPECIAL and player_role==Roster.KING:
   focus_lesson()
   return true
 return false

func map_input(e):
 var atlas=hud.atlas
 if atlas.expanded or eagle or not Roster.mouse_look(player_role):
  if e is InputEventMouseMotion and dragging_map:
   look_at_map(atlas.unproject(e.position))
   return true
  if e is InputEventMouseButton and e.pressed:
   if eagle and not atlas.expanded and hud.objective_rect.has_point(e.position): return hud.sidebar_click(e.position,player_role)
   var ally=hud.Field.ally_at(hud,e.position)
   if ally>=0:
    if e.button_index==1 and sim.u.has(ally): look_at_map(sim.u[ally].p)
    return true
   if atlas.expanded:
    if e.button_index==1 and atlas.toggle_filter(e.position): return true
    if e.button_index==1 and atlas.switch_rect().has_point(e.position):
     toggle_water()
     return true
    var spring=atlas.spring_at(e.position)
    if spring:
     if e.button_index==1 and (eagle or not Roster.mouse_look(player_role)):
      look_at_map(spring.p)
      set_map(false)
     elif e.button_index==2 and player_role==Roster.KING:
      if squad_ui.ids.size(): squad_ui.context(self,spring.p)
      else: issue(Cmd.GATHER_ONE,spring.p)
     elif e.button_index==MOUSE_BUTTON_MIDDLE: rally_at(e.position)
     return true
   if atlas.bounds.has_point(e.position):
    var p=sim.clamp_map(atlas.unproject(e.position))
    if placement==Cmd.SAIL and e.button_index==2:
     placement=-1
    elif placement==Cmd.SAIL and e.button_index==1:
     issue(Cmd.SAIL,p)
     placement=-1
    elif atlas.expanded and e.button_index==MOUSE_BUTTON_MIDDLE:
     rally_at(e.position)
    elif player_role==Roster.KING and e.button_index==2:
     var site=atlas.site_at(e.position) if atlas.expanded else null
     if squad_ui.ids.size(): squad_ui.context(self,site.p if site else p,e.shift_pressed)
     elif site: issue(Cmd.GATHER_ONE,site.p)
     elif (not atlas.expanded or atlas.filter_index<0) and sim.Vale.Isles.walkable(p): issue(Cmd.march(army,e.shift_pressed),p)
    elif player_role==Roster.KING and e.button_index==1:
     if atlas.expanded and not atlas.water_view: atlas.pin_site(e.position)
     focus=p
     dragging_map=true
    elif (eagle or Roster.click_hero(player_role)) and e.button_index==1:
     look_at_map(p)
     if atlas.expanded: set_map(false)
     else: dragging_map=true
    elif Roster.click_hero(player_role) and e.button_index==2:
     issue(Cmd.MOVE,p)
    elif player_role==Roster.KING and e.button_index in [4,5]:
     zoom=clampf(zoom+(3 if e.button_index==5 else -3),16,88)
    return true
   if atlas.panel.has_point(e.position) or atlas.expanded:
    if e.button_index==1: set_map(not atlas.expanded)
    return true
 return false

func pan_input(e):
 if (eagle or not Roster.mouse_look(player_role)) and not hud.atlas.expanded:
  if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_MIDDLE:
   panning=e.pressed
   return true
  if panning and e is InputEventMouseMotion:
   look_at_map(focus+world.point(e.position-e.relative)-world.point(e.position))
   return true
 return false

func king_shortcut(e,atlas):
 if e.keycode in [KEY_T,KEY_N,KEY_Q,KEY_E,KEY_F,KEY_G,KEY_H] or e.alt_pressed: hud.tools.page=hud.tools.CLOSED
 if e.keycode==KEY_R and not atlas.expanded and not tutorial:
  squad_ui.start_wall(self)
  return true
 if e.keycode==KEY_F2 and not atlas.expanded and not tutorial:
  hud.city.toggle(self)
  return true
 if squad_ui.shortcut(self,e): return true
 if e.keycode==KEY_Y and not atlas.expanded:
  placement=Cmd.FARM
  return true
 var fleet_keys=[KEY_I,KEY_O,KEY_P,KEY_J,KEY_K,KEY_U]
 if e.keycode in fleet_keys:
  if e.keycode==KEY_J and e.shift_pressed: return true
  if e.keycode==KEY_U: issue(Cmd.REINFORCE,Vector2.ZERO)
  else: issue(Cmd.SHIPBUILDING+fleet_keys.find(e.keycode))
  return true
 if e.keycode==KEY_G:
  issue(Cmd.AUTO_GATHER,Vector2.ZERO)
  return true
 if e.keycode==KEY_F:
  placement=-1
  issue(Cmd.HOME_GUARD,Vector2.ZERO)
  return true
 if e.keycode==KEY_Q and not atlas.expanded:
  var pin=hud.pinned_resource(get_viewport().get_mouse_position())
  issue(Cmd.GATHER_ONE if e.shift_pressed else Cmd.GATHER,pin.p if pin else aim_point())
  return true
 if e.keycode==KEY_Q and atlas.expanded:
  var cursor=get_viewport().get_mouse_position()
  var spring=atlas.spring_at(cursor)
  if spring: issue(Cmd.GATHER_ONE if e.shift_pressed else Cmd.GATHER,spring.p)
  elif atlas.bounds.has_point(cursor):
   var site=atlas.site_at(cursor)
   if site: issue(Cmd.GATHER_ONE if e.shift_pressed else Cmd.GATHER,site.p)
   elif atlas.filter_index<0: issue(Cmd.GATHER_ONE if e.shift_pressed else Cmd.GATHER,atlas.unproject(cursor))
  return true
 if e.keycode==KEY_T:
  army=(army+1)%4
  return true
 if e.keycode==KEY_E:
  if not atlas.expanded or atlas.bounds.has_point(get_viewport().get_mouse_position()):
   issue(Cmd.march(army,e.shift_pressed))
  return true
 return false

func _unhandled_input(e):
 if leaving: return
 if away_slot>=0 or remove_peer!=0 or (lobby.staging and confirm_leave):
  if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT: hud.click(e.position)
  elif e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE:
   remove_peer=0
   confirm_leave=false
   hud.buttons.clear()
  return
 if lobby.staging or matcher.visible():
  if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT: hud.click(e.position)
  elif e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_ESCAPE: leave_match(true)
  return
 if stroke.size():
  if me<0 or not active_input() or sim.u[me].hp<=0 or (e is InputEventKey and e.keycode==KEY_ESCAPE):
   stroke.clear()
  elif e is InputEventMouseMotion:
   var point=sim.clamp_map(world.point(e.position))
   if stroke[-1].distance_to(point)>=.55:
    if player_role==Roster.WIZARD and stroke.size()==Match.Warrior.SAMPLES:
     # Preserve the whole boundary during long, high-frequency mouse strokes.
     var compact=PackedVector2Array()
     for i in range(0,stroke.size(),2): compact.append(stroke[i])
     stroke=compact
    if stroke.size()<Match.Warrior.SAMPLES: stroke.append(point)
  elif e is InputEventKey and e.keycode==KEY_E and not e.pressed:
   var path=stroke
   stroke=PackedVector2Array()
   issue(Cmd.SECONDARY,path[-1],path)
   return
 if tutorial and tutorial_input(e): return
 if comms.handle(e) or votes.key(e): return
 if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_F8:
  toggle_graphics()
  return
 if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_ESCAPE:
  if build_open: set_build(false)
  elif confirm_leave: confirm_leave=false
  elif options: set_options(false)
  elif roster: set_roster(false)
  elif hud.atlas.expanded: set_map(false)
  elif hud.city.opened: hud.city.opened=false
  elif hud.tools.page!=hud.tools.CLOSED: hud.tools.page=hud.tools.CLOSED
  elif eagle: set_eagle(false)
  elif placement>=0: placement=-1
  elif player_role==Roster.KING and squad_ui.ids.size(): squad_ui.clear()
  elif me>=0 and sim.winner<0: set_options(true)
  elif mode!="menu": leave_match()
  elif hud.customizing: hud.customizing=false
  return
 if me<0 or options:
  if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT: hud.click(e.position)
  elif e is InputEventKey and e.pressed and not e.echo and mode=="menu" and not address.has_focus():
   match e.keycode:
    KEY_UP,KEY_DOWN: pick=posmod(pick+(1 if e.keycode==KEY_DOWN else -1),Roster.TEAM_SIZE)
    KEY_LEFT,KEY_RIGHT:
     hud.customizing=true
     choose_lineage(posmod(selection()+(1 if e.keycode==KEY_RIGHT else -1),Loadouts.count(pick)))
    KEY_ENTER,KEY_KP_ENTER: start(["solo","host","join"][hud.lobby_mode],true,true)
  return
 if sim.winner>=0:
  if e is InputEventMouseButton and e.pressed and e.button_index==1: hud.click(e.position)
  return
 if build_open and not (e is InputEventKey and e.keycode in [KEY_K,KEY_TAB,KEY_M]):
  if player_role==Roster.SHOOTER and e is InputEventKey and e.pressed and not e.echo:
   hud.ShooterHUD.key(hud,e.keycode)
  if e is InputEventMouseButton and e.pressed and e.button_index==1:
   if player_role==Roster.SHOOTER: hud.ShooterHUD.click(hud,e.position)
   else: hud.Build.click(hud,e.position)
  return
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_F7:
   hud.compact=not hud.compact
   return
  if e.keycode==KEY_TAB:
   set_roster(not roster)
   return
  if e.keycode==KEY_K and player_role!=Roster.KING and not roster and not tutorial_paused():
   if hud.atlas.expanded: set_map(false)
   set_build(not build_open)
   return
  if e.keycode==KEY_F and player_role==Roster.SHOOTER and not roster and not tutorial_paused():
   if hud.atlas.expanded: set_map(false)
   set_eagle(not eagle)
   return
  if e.keycode==KEY_Z and (player_role!=Roster.SHOOTER or e.shift_pressed or hud.atlas.expanded) and not roster and not tutorial_paused():
   if hud.atlas.expanded: rally_at(hud.get_local_mouse_position())
   elif placement<0: issue(Cmd.RALLY,aim_point())
   return
  if e.keycode==KEY_V:
   if hud.atlas.expanded:
    rally_at(hud.get_local_mouse_position())
   else: issue(Cmd.BACKUP,Vector2.ZERO)
   return
  if e.keycode==KEY_M: roster=false
 if roster:
  if e is InputEventMouseButton and e.pressed and e.button_index==1: hud.click(e.position)
  return
 if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_M:
  set_map(not hud.atlas.expanded)
  return
 if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_L and (not tutorial_paused() or tutorial.step==Tutorial.WATER):
  toggle_water()
  return
 if tutorial_paused():
  if e is InputEventMouseButton and e.pressed and e.button_index==1:
   if hud.atlas.expanded and hud.atlas.switch_rect().has_point(e.position): toggle_water()
   elif hud.atlas.panel.has_point(e.position) and not hud.atlas.bounds.has_point(e.position): set_map(not hud.atlas.expanded)
  return
 if (not hud.atlas.expanded and not hud.focused() and not Roster.mouse_look(player_role)
  and e is InputEventMouseButton and e.button_index==1 and e.pressed and hud.SHORTCUTS.has_point(e.position)):
  if hud.CHAT_BUTTON.has_point(e.position): comms.open_chat(e.shift_pressed)
  elif e.position.x>=hud.CHAT_BUTTON.end.x: set_options(true)
  else: set_roster(true)
  return
 if e is InputEventMouseButton and not e.pressed and e.button_index==1:
  dragging_map=false
  suppress_fire=false
 if player_role==Roster.KING and squad_ui.input(self,e): return
 if pan_input(e) or map_input(e): return
 var atlas=hud.atlas
 if player_role==Roster.KING and e is InputEventKey and e.pressed and not e.echo:
  if king_shortcut(e,atlas): return
 if atlas.expanded: return
 if eagle:
  if e is InputEventMouseButton and e.pressed:
   if e.button_index==4: hero_zoom=maxf(9.,hero_zoom-2.)
   if e.button_index==5: hero_zoom=minf(36.,hero_zoom+2.)
  if e is InputEventKey and e.pressed and e.keycode==KEY_SPACE: focus=sim.u[me].p
  return
 if not Roster.mouse_look(player_role) and e is InputEventMouseButton and e.pressed:
  if field_click(e): return
 if e is InputEventMouseMotion and Roster.mouse_look(player_role):
  var rate = .00082 if sim.u[me].scope else .0026
  yaw-=e.relative.x*rate
  pitch=clampf(pitch-e.relative.y*rate,-1.25,1.18)
 if e is InputEventMouseButton and e.pressed:
  if Roster.click_hero(player_role):
   match e.button_index:
    MOUSE_BUTTON_LEFT: issue(Cmd.MOVE,hero_destination(e.position))
    MOUSE_BUTTON_RIGHT:
     if player_role==Roster.WARRIOR: issue(Cmd.MOVE,hero_destination(e.position))
    MOUSE_BUTTON_WHEEL_UP: hero_zoom=maxf(9.,hero_zoom-2.)
    MOUSE_BUTTON_WHEEL_DOWN: hero_zoom=minf(36.,hero_zoom+2.)
  if player_role==Roster.SHOOTER:
   match e.button_index:
    MOUSE_BUTTON_LEFT: tap_fire=true
    MOUSE_BUTTON_RIGHT: issue(Cmd.THIRD)
    MOUSE_BUTTON_WHEEL_DOWN: issue(Cmd.NEXT_WEAPON)
    MOUSE_BUTTON_WHEEL_UP: issue(Cmd.PREV_WEAPON)
  if player_role==Roster.KING and e.button_index in [4,5]:
   # Keep the tile beneath the pointer stationary while zooming on the field.
   var next=clampf(zoom+(3 if e.button_index==5 else -3),16,88)
   focus=sim.clamp_map(focus+(world.point(e.position)-focus)*(1.-next/zoom))
   zoom=next
 if e is InputEventKey and e.pressed and not e.echo:
  if player_role==Roster.SHOOTER:
   var action=FPS.binding(e.keycode)
   if action>=0: issue(action)
  elif player_role==Roster.KING:
   if e.keycode==KEY_SPACE: focus=sim.u[me].p
   if e.keycode>=KEY_0 and e.keycode<=KEY_9:
    hud.production_click(posmod(e.keycode-KEY_1,10))
  else: hero_key(e)

func hero_key(e):
 var i = [KEY_Q,KEY_E,KEY_F,KEY_R].find(e.keycode)
 if i>=0 and e.ctrl_pressed:
  issue(Cmd.TRAIN_SKILL+i)
  return
 if i>=0 and Roster.click_hero(player_role) and not Match.Progress.rank(sim.u[me],i):
  var a=sim.u[me]
  var tip="Ultimate requires level 6" if i==3 and a.level<6 else ("Ctrl + "+hud.KEYS[i]+" to learn" if a.points else "Skill not learned   ·   K")
  sim.note(a,tip)
  return
 var trace_blade=player_role==Roster.WARRIOR and not Match.Warrior.front(sim.u[me])
 var trace_roots=player_role==Roster.WIZARD and not e.shift_pressed and sim.Wizard.Forest.elf(sim.u[me])
 if i==Cmd.SECONDARY and (trace_blade or trace_roots):
  stroke=PackedVector2Array([sim.clamp_map(aim_point())])
  return
 if i>=0 and e.shift_pressed and player_role==Roster.WIZARD:
  if i==0: issue(Cmd.MEND if sim.Arcana.human(sim.u[me]) else 0,sim.u[me].p)
  else: issue(Cmd.FROST+i-1)
 elif i>=0: issue(i)
 var j = [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0].find(e.keycode)
 if j>=0 and j<5:
  placement=-1
  issue(Cmd.POWER+j)
 if e.keycode==KEY_G and player_role!=Roster.KING: issue(Cmd.RESCUE,Vector2.ZERO)
 if e.keycode==KEY_B: issue(Cmd.RECALL)
 if e.keycode==KEY_SPACE:
  if player_role==Roster.WIZARD and sim.u[me].spell: issue(Cmd.CANCEL_CAST)
  else:
   following=true
   panning=false
   dragging_map=false
   focus=sim.u[me].p

func camera(dt):
 var cam = world.cam
 # Both hero views look down at the terrain. Give the thin
 # ground layers more depth precision and clip distant fogged geometry.
 var follows=me>=0 and (eagle or Roster.click_hero(sim.u[me].role))
 cam.near=.5 if follows else .05
 cam.far=192. if follows else 4000.
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 cam.fov=52
 if me<0:
  cam.position=world.Isles.CITY_SHIFT+Vector3(-69.4+sin(elapsed*.12)*1.1,11.2,10)
  cam.look_at(world.Isles.CITY_SHIFT+Vector3(-85,3.3,-5))
  return
 var a = sim.u[me]
 world.damage.sample(a,sim.clock,dt,tutorial_paused() or (options and mode=="solo"))
 var base = Vector3(a.p.x,sim.Arcana.elevation(sim.crowns,a.p),a.p.y)
 if a.role==Roster.SHOOTER and not eagle:
  cam.fov=(26 if a.weapon==1 else 54) if a.scope else 75
  cam.rotation=Vector3(pitch,yaw,0)
  cam.position=base+Vector3.UP*FPS.eye(a)
  world.damage.camera(cam,a,base,pitch,yaw)
 elif follows:
  # North stays up. All four screen corners hit the ground even at max zoom.
  hero_distance=lerpf(hero_distance,hero_zoom,1.-exp(-14.*dt))
  var pan=input_dir() if not tutorial_paused() and not build_open and not panning and not dragging_map else Vector2.ZERO
  if pan!=Vector2.ZERO: look_at_map(focus+pan*dt*hero_distance*2.)
  if following: focus=a.p
  else: base=Vector3(focus.x,sim.Arcana.elevation(sim.crowns,focus),focus.y)
  world.following=following
  cam.fov=46.
  cam.rotation=Vector3(-HERO_ANGLE,0,0)
  cam.position=base+Vector3.UP*.85+cam.basis.z*hero_distance
 else:
  if not tutorial_paused(): focus=sim.clamp_map(focus+input_dir()*dt*zoom*1.08)
  else: focus=focus.lerp(a.p,minf(1,dt*12))
  cam.projection=Camera3D.PROJECTION_ORTHOGONAL
  cam.size=zoom
  cam.position=world.pos(focus)+Vector3(0,39,29)
  cam.look_at(world.pos(focus))

func active_input():
 return not eagle and not build_open and not comms.busy() and not options and not roster and not hud.atlas.expanded

func wants_fire():
 return active_input() and not suppress_fire and (tap_fire or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))

func step_match():
 if mode=="join" and (leaving or sim.winner>=0 or not Roster.mouse_look(player_role)): return
 if dedicated or away_slot>=0:
  sim.tick(TICK_SECONDS)
  queue_effects(0)
  sim.effects.clear()
  seq+=1
  return
 var movement=input_dir().rotated(-yaw) if active_input() else Vector2.ZERO
 var aim=-Basis.from_euler(Vector3(pitch,yaw,0)).z
 var fire=wants_fire()
 tap_fire=false
 var stance=0
 if player_role==Roster.SHOOTER and active_input():
  if Input.is_key_pressed(KEY_CTRL): stance=FPS.CROUCH
  elif Input.is_key_pressed(KEY_SHIFT): stance=FPS.RUN
 if mode=="join":
  if not votes.paused and not stalled(): controls.rpc_id(1,last_state_tick,movement,aim,fire,stance)
  return
 if Roster.mouse_look(player_role): apply_controls(me,movement,aim,fire,stance)
 var first=sim.effects.size()
 var previous_wait=sim.u[me].wait
 var spell=sim.u[me].get("spell") if tutorial else null
 sim.tick(TICK_SECONDS)
 if tutorial:
  var hero=sim.u[me]
  if spell and not hero.spell: tutorial.released(hero,spell)
  tutorial.movement(hero,focus)
  tutorial.prepare(sim,hero)
  tutorial.shot(hero,fire,previous_wait)
 queue_effects(first)
 seq+=1

func play_battle(events,visibility):
 if me<0: return
 var listener=focus if player_role==Roster.KING or eagle else sim.u[me].p
 sound.battle(events,visibility,listener)

func play_effects():
 var hero=sim.u[me]
 var receipt=hero.get("receipt",{})
 sound.movement(hero)
 if hero.level>last_level:
  level_flash=elapsed
  sound.cue("level",-7)
 elif receipt and receipt.at>last_reward and sim.clock-receipt.at<1.:
  sound.cue("victory" if receipt.hero else "reward",-7 if receipt.hero else -15)
 last_level=hero.level
 if receipt: last_reward=receipt.at
 if player_role==Roster.SHOOTER and sim.u[me].hit_seq!=last_hit:
  var a=sim.u[me]
  last_hit=a.hit_seq
  if a.hit_until>sim.clock: sound.cue("critical" if a.critical or a.finish else "hit",-16)

func preview_spell():
 world.spell_preview={}
 if build_open: return
 if me>=0 and player_role==Roster.WIZARD and (not comms.busy() or comms.inspecting) and not options and not hud.atlas.expanded and sim.u[me].hp>0 and sim.winner<0:
  var caster=sim.u[me]
  if caster.spell:
   var spell=caster.spell
   var sections=sim.Wizard.layout(sim,caster,spell.q,true) if spell.action==Cmd.ULTIMATE and not sim.Wizard.Forest.elf(caster) and not sim.Arcana.human(caster) else []
   world.spell_preview={q=spell.q,walls=sections,site={},casting=true,aim=sim.Wizard.aim(sim,caster,aim_point())}
   return
  if caster.ranks.max()==0: return
  var q=sim.Wizard.aim(sim,caster,aim_point())
  var raising=caster.ranks[3]>0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
  if Input.is_key_pressed(KEY_SHIFT):
   world.spell_preview={q=q,walls=[],site={},shift=true}
   return
  if sim.Arcana.human(caster):
   world.spell_preview={q=q,walls=[],site={},arcana=true,raising=raising}
   return
  if sim.Wizard.Forest.elf(caster):
   world.spell_preview={q=q,walls=[],site={},forest=true,raising=raising}
   return
  var walls=sim.Wizard.layout(sim,caster,q,true) if raising else []
  world.spell_preview={q=q,walls=walls,site=sim.Wizard.summon_site(sim,caster,q) if caster.ranks[2]>0 else {}}

func advance_match(dt):
 if votes.frozen(): return
 var previous_tick=seq
 acc+=minf(dt,TICK_SECONDS*MAX_CATCH_UP_TICKS)
 while acc>=TICK_SECONDS:
  acc-=TICK_SECONDS
  # A client samples one input per rendered frame. A catch-up burst would
  # replace a short press with its release before the server can tick.
  if mode=="join" and acc>=TICK_SECONDS: continue
  step_match()
 # A slow frame may advance several ticks. Send only the freshest world.
 if mode=="host" and seq/TICKS_PER_SNAPSHOT!=previous_tick/TICKS_PER_SNAPSHOT:
  send_state()

func _process(dt):
 elapsed+=dt
 check_connections()
 votes.update()
 if leaving:
  share_address.hide()
  hud.queue_redraw()
  return
 if away_slot>=0:
  if mode=="host":
   if not peers.is_empty(): advance_match(dt)
  elif elapsed>=break_until: reset("Seat hold expired. Join again.")
  hud.queue_redraw()
  return
 if dedicated:
  if not peers.is_empty():
   advance_match(dt)
  elif empty_since>=0 and (sim.winner>=0 or elapsed-empty_since>=EMPTY_RESET_SECONDS):
   votes.reset()
   seats=Reconnect.Seats.new()
   sim=Match.new()
   sim.Bots.draft(sim,randi_range(0,sim.Bots.LINEUPS.size()-1))
   empty_since=-1.
   seq=0
   acc=0.
  return
 if tutorial and tutorial.step==Tutorial.INSPECT:
  if comms.inspecting: tutorial.inspect(hud,hud.get_local_mouse_position())
  else: tutorial.inspected=false
 marker-=dt
 address.visible=mode=="menu" and hud.lobby_mode==2
 if lobby.staging:
  share_address.visible=mode=="host" and not confirm_leave and remove_peer==0
  # Keep the existing acknowledged stream alive without running simulation ticks.
  if mode=="host": lobby.refresh_holds(seats,elapsed)
  if mode=="host" and elapsed>=next_roster and not peers.is_empty():
   next_roster=elapsed+.4
   seq+=1
   send_state()
 elif me>=0 and not tutorial_paused() and not (options and mode=="solo"):
  advance_match(dt)
 if sim.winner>=0:
  roster=false
  if options: set_options(false)
  if hud.atlas.expanded: set_map(false)
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 if me>=0 and sim.u[me].hp<=0: placement=-1
 camera(dt)
 if me>=0: play_effects()
 world.preview_race=selection() if me<0 and pick==Roster.KING else -1
 world.showcase(selection() if me<0 and hud.customizing else -1,side,elapsed,pick)
 preview_spell()
 if me>=0: world.adapt(dt)
 world.inspect_aura=comms.inspecting
 world.render(sim,me,dt)
 if DisplayServer.get_name()!="headless": sound.score.update(self,dt,sound.muted)
 hud.refresh_frame()
