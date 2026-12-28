extends SceneTree
var clients=[]
var host
var tickets=[]
var last=0
var reconnects=0
var recoveries=0
var step=0
var pause_until=0.
var peak_lag=0
var frames=0
var ready=false
var deadline=10.
var next_event=13.
var next_report=60.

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

func _initialize():
 Engine.max_fps=40
 run.call_deferred()

func run():
 host=seat(0,true)
 host.set_process(false)
 for i in 8:
  var c=seat(i)
  c.set_process(false)
  c.address.text="127.0.0.1"
  clients.append(c)
 for c in clients: c.start("join")
 ready=true

func fail(msg):
 print("FAILED ",msg," ",host.elapsed," ",host.peers.size())
 for c in clients: print(c.me," ",c.mode," ",c.last_state_tick," ",c.status)
 ready=false
 quit(1)
 return true

func _process(dt):
 if not ready: return false
 host._process(dt)
 var connected=0
 for i in 8:
  var c=clients[i]
  c.elapsed+=dt
  c.check_connections()
  if c.me>=0:
   if c.me!=i or (tickets.size()==8 and tickets[i]!=c.retry.ticket): return fail("wrong slot")
   if c.panning or c.tap_fire: return fail("stale controls")
   if not c.stalled(): connected+=1
   c.advance_match(dt)
   c.sim.effects.clear()
   if c.last_state_tick>0: peak_lag=maxi(peak_lag,host.seq-c.last_state_tick)
 if host.elapsed>deadline and (connected!=8 or host.peers.size()!=8): return fail("timeout")
 if connected==8 and host.peers.size()==8 and tickets.is_empty():
  for c in clients: tickets.append(c.retry.ticket)
  print("READY ",host.elapsed)
 if host.elapsed>=next_event and host.elapsed<1310 and connected==8:
  var index=step%8
  var c=clients[index]
  if step%11==0:
   for j in 8:
    var participant=clients[j]
    if j%4==1: participant.tap_fire=true
    participant.panning=true
    participant.marker=.7
    host.disconnect_client(participant.multiplayer.get_unique_id())
    reconnects+=1
  elif step%3==0:
   host.disconnect_client(c.multiplayer.get_unique_id())
   reconnects+=1
   if step%6==0:
    host.disconnect_client(clients[(index+4)%8].multiplayer.get_unique_id())
    reconnects+=1
  elif step%3==1:
   c.last_state_tick-=1
   recoveries+=1
  else:
   for j in 8:
    var player=clients[j]
    var a=player.sim.u[j]
    if a.role==3: player.issue(player.Cmd.TRAIN,Vector2.ZERO)
    elif a.role==1: player.issue(player.Cmd.NEXT_WEAPON,Vector2.ZERO)
    else: player.issue(player.Cmd.MOVE,a.home+Vector2.RIGHT*((step%5)-2)*3.)
  step+=1
  deadline=host.elapsed+8.
  next_event+=13.
 if host.elapsed>=next_report:
  print("minute ",roundi(next_report/60)," peers ",connected," tick ",host.seq," drops ",reconnects," resyncs ",recoveries," max observed lag ",peak_lag," memory ",OS.get_static_memory_usage())
  next_report+=60.
 if host.elapsed>1320 or host.sim.winner>=0:
  print("DONE connected ",connected," seconds ",host.sim.clock," drops ",reconnects," resyncs ",recoveries)
  ready=false
  for c in clients: c.multiplayer.multiplayer_peer.close()
  host.multiplayer.multiplayer_peer.close()
  quit()
 return false
