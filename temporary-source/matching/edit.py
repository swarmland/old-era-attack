p='game.gd'
s=open(p).read().replace('var lobby=Lobby.new()', '''var lobby=Lobby.new()
const Matching=preload("res://matchmaking.gd")
var matcher=Matching.new()''').replace(' lobby=Lobby.new()\n share_address.hide()', ' lobby=Lobby.new()\n matcher=Matching.new()\n share_address.hide()')
s=s.replace('hud.lobby_mode==2: start("join")','hud.lobby_mode==2: start("join",true,true)').replace('net.create_server(PORT,Roster.SIZE)','net.create_server(PORT,Roster.SIZE+Matching.EXTRA_CONNECTIONS)').replace('net.create_server(PORT,Roster.SIZE-1)','net.create_server(PORT,Roster.SIZE-1+Matching.EXTRA_CONNECTIONS)')
s=s.replace(' waiting[peer]={since=elapsed,nonce=nonce}',' waiting[peer]={since=elapsed,nonce=nonce,browsing=false,refresh=0.,claim_at=0.}')
s=s.replace(' var slot=retry.slot if retry.slot>=0 else Roster.slot(side,pick)',''' if matcher.requested and retry.ticket.is_empty():
  request_slot.rpc_id(1,Matching.BROWSE,0,Replication.VERSION,"",lobby.proof(nonce,Matching.BROWSE,0))
  return
 var slot=retry.slot if retry.slot>=0 else Roster.slot(side,pick)''')
s=s.replace('  if kind=="join":\n   mode="connecting"', '  if kind=="join":\n   matcher.requested=stage and retry.ticket.is_empty()\n   mode="connecting"')
s=s.replace(' if not Roster.valid(slot):\n  accept_slot.rpc_id(peer,-1)',''' if slot==Matching.BROWSE and ticket.is_empty():
  waiting[peer].browsing=true
  waiting[peer].since=elapsed
  send_board(peer)
  return
 admit_peer(peer,slot,choice,ticket)

func send_board(peer,rejected=false):
 var entry=waiting[peer]
 entry.refresh=elapsed+1.
 var remaining=ceili(Matching.BROWSE_SECONDS-(elapsed-entry.since))
 seat_board.rpc_id(peer,Matching.board(sim,seats,elapsed),not lobby.staging,remaining,rejected)

@rpc("authority","call_remote","reliable",2)
func seat_board(states:PackedInt32Array,live:bool,remaining:int,rejected:bool):
 if mode!="connecting" or not matcher.requested or joining_slot>=0 or not Matching.valid(states): return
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
 if elapsed-entry.since>=Matching.BROWSE_SECONDS or elapsed<entry.claim_at: return
 entry.claim_at=elapsed+.2
 var states=Matching.board(sim,seats,elapsed)
 if not Matching.available(states,slot) or states[slot]!=expected or sim.winner>=0:
  send_board(peer,true)
  return
 admit_peer(peer,slot,choice,"")

func admit_peer(peer,slot,choice,ticket):
 if not Roster.valid(slot):
  accept_slot.rpc_id(peer,-1)''')
s=s.replace(' retry.slot=slot\n retry.ticket=ticket',''' if matcher.visible():
  side=Roster.team(slot)
  pick=Roster.role(slot)
  matcher=Matching.new()
 retry.slot=slot
 retry.ticket=ticket''')
s=s.replace('   if elapsed-waiting[peer].since>Replication.TIMEOUT_SECONDS: disconnect_client(peer)','''   var entry=waiting[peer]
   if elapsed-entry.since>=(Matching.BROWSE_SECONDS if entry.browsing else Replication.TIMEOUT_SECONDS):
    disconnect_client(peer)
   elif entry.browsing and elapsed>=entry.refresh: send_board(peer)''')
s=s.replace(' if lobby.staging:\n  if e is InputEventMouseButton',' if lobby.staging or matcher.visible():\n  if e is InputEventMouseButton')
open(p,'w').write(s)
