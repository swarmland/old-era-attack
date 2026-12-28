p='game.gd'
s=open(p).read().replace('var address\n','''var address
const Lobby=preload("res://lobby.gd")
var lobby=Lobby.new()
var locked=true
var share_address
var next_roster=0.
''').replace(' multiplayer.connected_to_server.connect(request_seat)\n','')
s=s.replace(' address.placeholder_text="Host IP address"', ''' address.placeholder_text="Paste invite or enter host address"
 address.max_length=320
 address.text_changed.connect(func(value): address.secret=value.strip_edges().begins_with(Lobby.PREFIX))
 share_address=LineEdit.new()
 hud.add_child(share_address)
 share_address.add_theme_stylebox_override("normal",entry)
 share_address.add_theme_font_size_override("font_size",17)
 share_address.max_length=253
 share_address.placeholder_text="Reachable host address"
 share_address.hide()
 share_address.text_changed.connect(func(value):
  lobby.endpoint=value.strip_edges()
  lobby.feedback_until=0.)
''')
s=s.replace(' if mode=="host": waiting[peer]=elapsed\n\nfunc request_seat():',''' if mode!="host": return
 var nonce=Lobby.random_key()
 waiting[peer]={since=elapsed,nonce=nonce}
 request_seat.rpc_id(peer,nonce)

@rpc("authority","call_remote","reliable")
func request_seat(nonce:String):''').replace('request_slot.rpc_id(1,slot,selection(),Replication.VERSION,retry.ticket)','request_slot.rpc_id(1,slot,selection(),Replication.VERSION,retry.ticket,lobby.proof(nonce,slot,selection()))')
s=s.replace(' var saved=retry\n reset()',' var saved=retry\n var route=lobby\n reset()\n lobby=route\n lobby.staging=false')
s=s.replace(' waiting.clear()',' waiting.clear()\n lobby=Lobby.new()\n share_address.hide()\n share_address.clear()')
s=s.replace('func start(kind,randomize_bots=true):\n if kind=="join" and address.text.strip_edges().is_empty():\n  status="Enter the host address"','''func copy_invite():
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
  suppress_fire=true

func start(kind,randomize_bots=true,stage=false):
 if kind=="join" and retry.ticket.is_empty() and not lobby.parse(address.text):
  status="Check your invite or host address"''')
s=s.replace('net.create_client(address.text.strip_edges(),PORT)','net.create_client(lobby.endpoint,PORT)')
s=s.replace(' mode=kind\n',''' if kind=="host" and stage:
  lobby.create(locked)
  share_address.text=lobby.endpoint
  share_address.show()
  next_roster=elapsed
 mode=kind
''')
s=s.replace('if Roster.mouse_look(player_role): Input.mouse_mode=Input.MOUSE_MODE_CAPTURED\n print("Crownfall','if not lobby.staging and Roster.mouse_look(player_role): Input.mouse_mode=Input.MOUSE_MODE_CAPTURED\n print("Crownfall')
s=s.replace('version:int=0,ticket:String="")','version:int=0,ticket:String="",response:String="")').replace(' if not Roster.valid(slot):\n  accept_slot',''' var nonce=waiting[peer].nonce
 waiting[peer].nonce=""
 if nonce.is_empty() or not lobby.accepts(nonce,slot,choice,response):
  accept_slot.rpc_id(peer,Lobby.DENIED)
  return
 if not Roster.valid(slot):
  accept_slot''')
s=s.replace('   -2: reset','   Lobby.DENIED: reset("Private or expired invite. Ask the host for a new one.")\n   -2: reset')
s=s.replace('return mode=="host" and streams.has(peer)','return mode=="host" and not lobby.staging and streams.has(peer)')
s=s.replace('length:int,orders:Dictionary):','length:int,orders:Dictionary,staging:bool):').replace(' last_state_tick=tick\n',''' last_state_tick=tick
 if lobby.staging and not staging and me>=0 and Roster.mouse_look(player_role):
  Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
  suppress_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
 lobby.staging=staging
''').replace('  retry.connected()','  retry.connected()\n  address.clear()\n  address.secret=false')
s=s.replace('frame[2],sim.rallies[team])','frame[2],sim.rallies[team],lobby.staging)').replace('elapsed-waiting[peer]>','elapsed-waiting[peer].since>')
s=s.replace(' if tutorial and tutorial_input(e):',''' if lobby.staging:
  if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT: hud.click(e.position)
  elif e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE: leave_match()
  return
 if tutorial and tutorial_input(e):''')
s=s.replace('start(["solo","host","join"][hud.lobby_mode])','start(["solo","host","join"][hud.lobby_mode],true,true)')
s=s.replace(' if me>=0 and not tutorial_paused() and not (options and mode=="solo"):', ''' if lobby.staging:
  # Keep the existing acknowledged stream alive without running simulation ticks.
  if mode=="host" and elapsed>=next_roster and not peers.is_empty():
   next_roster=elapsed+.4
   seq+=1
   send_state()
 elif me>=0 and not tutorial_paused() and not (options and mode=="solo"):''')
open(p,'w').write(s)
