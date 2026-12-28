from helpers import edit
edit("replication.gd",("# Shooter purchase IDs now buy unique armor pieces.\nconst VERSION=25","# Host shutdown and player removal now have explicit reliable notifications.\nconst VERSION=26"))
edit("game.gd",("var leaving=false",'''const LEAVE_TIMEOUT=2.
var leaving=false
var leave_reason=""
var closing={}
var remove_peer=0
var quitting=false'''),(''' world=preload("res://world.gd").new()''',''' get_tree().auto_accept_quit=false
 world=preload("res://world.gd").new()'''),('func peer_connected(peer):\n if mode!="host": return','''func peer_connected(peer):
 if mode!="host": return
 if leaving:
  multiplayer.multiplayer_peer.disconnect_peer(peer)
  return'''),(''' if leaving:
  reset()
  return
 if retry.ticket''',''' if leaving:
  finish_leave()
  return
 if retry.ticket'''),('''func leave_match():
 if mode!="join" or sim.winner>=0:
  reset()
  return
 if leaving: return
 leaving=true
 connecting=elapsed
 release_slot.rpc_id(1)''','''func finish_leave():
 if quitting:
  multiplayer.multiplayer_peer.close()
  get_tree().quit()
 else:
  reset(leave_reason)

func leave_match():
 if leaving or dedicated: return
 leaving=true
 connecting=elapsed
 if mode=="host":
  multiplayer.multiplayer_peer.refuse_new_connections=true
  for peer in peers.keys()+waiting.keys(): end_connection(peer,false)
  if closing.is_empty(): finish_leave()
 elif mode=="join" or (mode=="connecting" and joining_slot>=0):
  release_slot.rpc_id(1)
 else: finish_leave()

# Revoke authority immediately, but leave the transport up briefly so the
# remote UI can distinguish a deliberate disconnect from packet loss.
func end_connection(peer:int,removed:bool):
 if mode!="host" or (not peers.has(peer) and not waiting.has(peer)): return
 if peers.has(peer): seats.release(peers[peer])
 drop(peer)
 closing[peer]=elapsed+LEAVE_TIMEOUT
 session_ended.rpc_id(peer,removed)

func confirm_removal():
 var peer=remove_peer
 remove_peer=0
 if mode!="host" or leaving or not peers.has(peer): return
 end_connection(peer,true)

@rpc("authority","call_remote","reliable")
func session_ended(removed:bool):
 if mode not in ["join","connecting"] or leaving: return
 leaving=true
 connecting=elapsed
 leave_reason="The host removed you from the session." if removed else "The host closed the session."
 retry=Reconnect.Retry.new()
 release_slot.rpc_id(1)'''),(''' if mode!="host" or not peers.has(peer): return
 seats.release(peers[peer])
 disconnect_client(peer)

func drop(peer):
 waiting.erase(peer)''',''' if mode!="host": return
 if peers.has(peer): seats.release(peers[peer])
 elif not closing.has(peer): return
 disconnect_client(peer)

func drop(peer):
 closing.erase(peer)
 if remove_peer==peer: remove_peer=0
 waiting.erase(peer)'''),('func _notification(what):\n if what==NOTIFICATION_APPLICATION_FOCUS_OUT','''func _notification(what):
 if what==NOTIFICATION_WM_CLOSE_REQUEST and not dedicated and is_node_ready():
  quitting=true
  leave_match()
 elif what==NOTIFICATION_APPLICATION_FOCUS_OUT'''),('func set_roster(open):\n','func set_roster(open):\n remove_peer=0\n'),(' leaving=false\n outgoing=', ''' leaving=false
 leave_reason=""
 closing.clear()
 remove_peer=0
 outgoing='''),('''func check_connections():
 if leaving:
  if elapsed-connecting>2.: reset()''','''func check_connections():
 if mode=="host":
  for peer in closing.keys():
   if elapsed>=closing[peer]: disconnect_client(peer)
 if leaving:
  if (mode=="host" and closing.is_empty()) or elapsed-connecting>=LEAVE_TIMEOUT: finish_leave()'''),(''' check_connections()
 if dedicated:''',''' check_connections()
 if leaving:
  hud.queue_redraw()
  return
 if dedicated:'''),(''' if leaving: return
 if lobby.staging or matcher.visible():''',''' if leaving: return
 if remove_peer!=0 or (lobby.staging and confirm_leave):
  if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT: hud.click(e.position)
  elif e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE:
   remove_peer=0
   confirm_leave=false
   hud.buttons.clear()
  return
 if lobby.staging or matcher.visible():'''),('  elif e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE: leave_match()','  elif e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_ESCAPE: request_leave()'),('  elif mode!="menu": reset()','  elif mode!="menu": leave_match()'),('func finish_leave():','''func request_leave():
 if mode=="host" and (not peers.is_empty() or not waiting.is_empty()):
  confirm_leave=true
  hud.buttons.clear()
 else: leave_match()

func finish_leave():'''),(' if mode!="connecting": return\n if slot==Reconnect.', ' if mode!="connecting" or leaving: return\n if slot==Reconnect.'),(' if mode not in ["connecting","join"] or not Roster.valid(slot)', ' if leaving or mode not in ["connecting","join"] or not Roster.valid(slot)'))
