from helpers import edit
edit("replication.gd",("const VERSION=26","const VERSION=27"))
edit("reconnect.gd",("const HOLD_SECONDS=30.","const HOLD_SECONDS=30.\nconst BREAK_SECONDS=90."))
edit('game.gd',('var retry=Reconnect.Retry.new()', '''var retry=Reconnect.Retry.new()
var away_slot=-1
var break_until=0.'''),
('func _finish_leave():','''func _take_break():
 if me<0 or lobby.staging or leaving or sim.winner>=0: return
 if mode=="host":
  away_slot=me
  seats.deadlines[me]=INF
  sim.Bots.handoff(sim,me,false)
  me=-1
  set_options(false)
  comms.reset()
  sound.reset()
  world.hide()
 elif mode=="join":
  leaving=true
  connecting=elapsed
  break_until=elapsed+Reconnect.BREAK_SECONDS
  _reserve_break.rpc_id(1)

@rpc("any_peer","reliable")
func _reserve_break():
 var peer=multiplayer.get_remote_sender_id()
 if mode!="host" or lobby.staging or not peers.has(peer): return
 var slot=peers[peer]
 drop(peer)
 seats.deadlines[slot]=elapsed+Reconnect.BREAK_SECONDS
 closing[peer]=elapsed+LEAVE_TIMEOUT
 _break_confirmed.rpc_id(peer)

@rpc("authority","reliable")
func _break_confirmed():
 if mode!="join" or not leaving or break_until<=0.: return
 away_slot=me
 _release_slot.rpc_id(1)

func _finish_leave():'''),
(' else:\n  reset(leave_reason)',''' elif mode=="join" and away_slot>=0:
  var saved=[retry,lobby,break_until]
  reset()
  retry=saved[0]
  lobby=saved[1]
  break_until=saved[2]
  away_slot=retry.slot
 else:
  reset(leave_reason)'''),
('func reset(msg=""):', '''func reset(msg=""):
 away_slot=-1
 break_until=0.
 world.show()'''),
('if remove_peer!=0 or (lobby.staging and confirm_leave):','if away_slot>=0 or remove_peer!=0 or (lobby.staging and confirm_leave):'),
(' if not dedicated: queue_effects(first)',' if not dedicated and away_slot<0: queue_effects(first)'),
(' if dedicated:\n  sim.tick',' if dedicated or away_slot>=0:\n  sim.tick'),
(' if dedicated:\n  if not peers.is_empty():',''' if away_slot>=0:
  if mode=="host":
   if not peers.is_empty() and sim.winner<0: advance_match(dt)
  elif elapsed>=break_until: reset("Seat hold expired. Join again.")
  hud.queue_redraw()
  return
 if dedicated:
  if not peers.is_empty():'''),
(' if not Roster.valid(slot):\n  accept_slot.rpc_id(peer,-1)',' if not Roster.valid(slot):\n  accept_slot.rpc_id(peer,-1)'))
edit('comms.gd',('if not game.dedicated and (all_chat','if game.me>=0 and (all_chat'))
edit('hud.gd',(' if game.matcher.visible():\n  LobbyHUD.draw_picker', ''' if game.away_slot>=0:
  LobbyHUD.draw_break(self)
  return
 if game.matcher.visible():
  LobbyHUD.draw_picker'''))
