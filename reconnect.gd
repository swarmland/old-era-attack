extends RefCounted

# Match-local capabilities. Never include them in shared views, logs or saves.
const HOLD_SECONDS=30.
const RETRY_SECONDS=20.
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

 func hold(slot:int,now:float):
  if tickets.has(slot): deadlines[slot]=now+HOLD_SECONDS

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

 func connected():
  until=0.
  next_attempt=0.
  attempts=0
