extends SceneTree

const Match=preload("res://sim/match.gd")
const Snapshot=preload("res://net/snapshot.gd")
const Stream=preload("res://net/state_stream.gd")
const Reconnect=preload("res://net/reconnect.gd")
var failures=0

func check(ok:bool,label:String):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func _initialize():
 var seats=Reconnect.Seats.new()
 var ticket=seats.admit(2)
 check(ticket.length()==48 and seats.check(2,ticket,1.)==Reconnect.STILL_CONNECTED,"Active seat cannot be displaced")
 seats.hold(2,1.)
 check(seats.check(2,"",2.)==Reconnect.RESERVED,"Guest cannot take held seat")
 check(seats.check(2,"wrong",2.)==Reconnect.EXPIRED and seats.check(3,ticket,2.)==Reconnect.EXPIRED,"Tickets are seat specific")
 check(seats.check(2,ticket,599.)==2 and seats.admit(2)==ticket,"Original player can return before expiry")
 seats.hold(2,40.)
 check(seats.check(2,ticket,40.+Reconnect.HOLD_SECONDS)==Reconnect.EXPIRED and seats.check(2,"",40.+Reconnect.HOLD_SECONDS)==2,"Reservation expires at deadline")
 check(seats.admit(2)!=ticket and Reconnect.Seats.new().check(2,ticket,71.)==Reconnect.EXPIRED,"Replacement and new match invalidate old ticket")
 var retry=Reconnect.Retry.new()
 retry.schedule(5.)
 check(retry.next_attempt==5.5,"First retry waits half a second")
 for n in range(6): retry.schedule(6.+n)
 check(retry.until==605. and retry.next_attempt==14.,"Retries back off without extending deadline")
 var host=Match.new()
 var client=Match.new()
 var before=Snapshot.encode(client,[])
 host.u[0].hp-=1
 var good=bytes_to_var(Snapshot.encode(host,[]))
 for kind in ["missing unit position","missing cooldown","invalid health","malformed rally","incomplete event"]:
  var state=good.duplicate(true)
  var orders={}
  match kind:
   "missing unit position": state[0][8].erase("p")
   "missing cooldown": state[0][0].cd=[]
   "invalid health": state[0][8].hp=NAN
   "malformed rally": orders[0]={}
   "incomplete event": state[9]=[[]]
  check(not Snapshot.install(client,state,0,orders) and Snapshot.encode(client,[])==before,"Atomic rejection of "+kind)
 check(not Stream.install(client,0,2,[],{}),"Reject truncated stream")
 check(Snapshot.install(client,good,0,{}) and client.u[0].hp==host.u[0].hp,"Next complete update restores sync")
 host.humans[3]=true
 for site in host.u.values():
  if site.k=="tree" and site.rich:
   host.Bots.rally(host,host.u[3],site.p)
   break
 var camp=host.rallies[0].get(3,{}).get("camp",-1)
 check(camp>=0,"Rally targets a forest")
 host.u.erase(camp)
 host.Bots.plan(host,0,false)
 check(host.rallies[0].is_empty(),"Removed camp releases rally")
 quit(failures)
