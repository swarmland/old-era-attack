extends RefCounted

# Match-local capabilities. Never include them in shared views, logs or saves.
const HOLD_SECONDS=600.
const BREAK_SECONDS=HOLD_SECONDS
const RETRY_SECONDS=HOLD_SECONDS
const ATTEMPT_SECONDS=5.
const TOKEN_BYTES=24
const RESERVED=-3
const EXPIRED=-4
const STILL_CONNECTED=-5

class Seats:
 var tickets={}
 var deadlines={}

 func check(slot:int,ticket:String,now:float) -> int:
  if deadlines.has(slot) and now>=deadlines[slot]: release(slot)
  if not ticket.is_empty():
   if tickets.get(slot,"")!=ticket: return EXPIRED
   if not deadlines.has(slot): return STILL_CONNECTED
  elif deadlines.has(slot): return RESERVED
  return slot

 func admit(slot:int) -> String:
  if not tickets.has(slot):
   tickets[slot]=Crypto.new().generate_random_bytes(TOKEN_BYTES).hex_encode()
  deadlines.erase(slot)
  return tickets[slot]

 func hold(slot:int,now:float,duration:float=HOLD_SECONDS):
  if tickets.has(slot): deadlines[slot]=now+duration

 func release(slot:int):
  tickets.erase(slot)
  deadlines.erase(slot)

class Retry:
 var ticket=""
 var slot=-1
 var until=0.
 var next_attempt=0.
 var attempts=0

 func schedule(now:float):
  if until==0.: until=now+RETRY_SECONDS
  next_attempt=now+minf(3.,.5*pow(2.,mini(attempts,3)))
  attempts+=1

 # A prolonged outage can need dozens of attempts. Drop only the failed
 # transport once the previous world and snapshot baseline have been cleared.
 func clear_connection(game):
  if game.mode=="connecting" and until>0.:
   game.mode="menu"
   game.multiplayer.multiplayer_peer.close()
   game.multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
   game.joining_slot=-1
   return
  var route=game.lobby
  game.reset()
  game.lobby=route
  game.lobby.staging=false
  game.retry=self

 func poll(game):
  if game.elapsed>=until:
   game.reset("Reconnect timed out. Join again.")
  elif next_attempt>0.:
   if game.elapsed>=next_attempt:
    next_attempt=0.
    game.connecting=game.elapsed
    game.start("join")
    if game.multiplayer.multiplayer_peer is OfflineMultiplayerPeer: game.connection_lost("Retry failed")
  elif game.elapsed-game.connecting>ATTEMPT_SECONDS: game.connection_lost("Retry timed out")

 func connected():
  until=0.
  next_attempt=0.
  attempts=0

# The local player can step away while the same authority serves guests.
static func park_host(game):
 game.votes.forget(game.me)
 game.away_slot=game.me
 game.seats.deadlines[game.me]=INF
 game.sim.Bots.handoff(game.sim,game.me,false)
 game.me=-1
 game.set_options(false)
 game.comms.reset()
 game.sound.reset()
 game.world.hide()

static func resume(game):
 var slot=game.away_slot
 if slot<0: return
 game.away_slot=-1
 game.hud.buttons.clear()
 if game.mode=="host":
  game.seats.release(slot)
  game.sim.Bots.handoff(game.sim,slot,true)
  game.world.show()
  game.begin(slot)
  if game.sim.winner>=0: Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 elif game.elapsed<game.break_until:
  game.retry.schedule(game.elapsed)
  game.retry.next_attempt=game.elapsed
  game.retry.until=minf(game.retry.until,game.break_until)
  game.break_until=0.
  game.mode="connecting"
 else: game.reset("Seat hold expired. Join again.")
