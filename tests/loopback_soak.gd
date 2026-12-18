extends "res://tests/test_comms.gd"
# Long-running localhost companion to the short connection tests.
# Every client has its own SceneMultiplayer branch in one headless process.
var server
var clients=[]
var joins=0
var recoveries=0
var resets=0
var repairs=0
var visits=[0,0,0,0,0,0,0,0]
var duration=300

func _initialize():
 var args=OS.get_cmdline_user_args()
 if args and args[0].is_valid_int(): duration=int(args[0])
 if duration<=0 or DisplayServer.get_name()!="headless":
  push_error("Use --headless and a positive duration in seconds")
  quit(1)
  return
 Engine.max_fps=30
 exercise.call_deferred()

func join_seat(g,slot):
 g.address.text="127.0.0.1"
 g.side=slot/4
 g.pick=slot%4
 g.start("join")
 for i in 240:
  await process_frame
  if g.me==slot and g.seq>1:
   joins+=1
   visits[slot]+=1
   return true
 push_error("Could not join "+str(slot)+" "+g.status)
 return false

func leave_seat(g):
 g.leave_match()
 for i in 240:
  await process_frame
  if g.mode=="menu": return true
 push_error("Could not leave "+str(g.me))
 return false

func exercise():
 for i in 2:
  var g=seat(i*4)
  g.sound.muted=true
  clients.append(g)
 server=seat(0,true)
 var deadline=Time.get_ticks_msec()+duration*1000
 var cycle=0
 var roles=[0,1]
 while Time.get_ticks_msec()<deadline:
  if server.sim.winner>=0:
   for c in clients: c.reset()
   for i in 240:
    await process_frame
    if server.seq==0 and server.peers.is_empty(): break
   if server.seq!=0:
    push_error("Server failed to reset")
    quit(1)
    return
   resets+=1
  for i in 2:
   var c=clients[i]
   if c.me>=0: continue
   if not await join_seat(c,i*4+roles[i]):
    quit(1)
    return
   roles[i]=(roles[i]+1)%4
  for j in 25:
   await create_timer(1.).timeout
   if server.sim.winner>=0: break
   for c in clients:
    if c.mode!="join" or c.stalled() or server.seq-c.last_state_tick>20 or c.sim.clock>server.sim.clock+.001:
     push_error("Drift in cycle %s slot %s %s client %d server %d"%[cycle,c.me,c.mode,c.last_state_tick,server.seq])
     quit(1)
     return
   # Force a full refresh without interrupting the healthy peer.
   if j==10:
    clients[cycle%2].last_state_tick-=1
    repairs+=1
  if server.sim.winner>=0: continue
  var guest=clients[cycle%2]
  var original=guest.me
  if cycle%4 in [0,1]:
   var peer=guest.multiplayer.get_unique_id()
   server.disconnect_client(peer)
   for i in 375:
    await process_frame
    if guest.me==original and guest.multiplayer.get_unique_id()!=peer and guest.seq>1: break
   if server.sim.winner>=0: continue
   if guest.me!=original or guest.multiplayer.get_unique_id()==peer or guest.seq<=1:
    push_error("Failed to resume "+str(original))
    quit(1)
    return
   recoveries+=1
  if not await leave_seat(guest):
   quit(1)
   return
  cycle+=1
  print("Cycle ",cycle," sim ",int(server.sim.clock)," joins ",joins," recoveries ",recoveries,
   " baselines ",repairs," resets ",resets," nodes ",get_node_count(),
   " orphans ",Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
 for c in clients: c.reset()
 await create_timer(.5).timeout
 if not server.peers.is_empty() or not server.streams.is_empty():
  push_error("Unreleased peers")
  quit(1)
  return
 print("Loopback complete. Joins per seat ",visits)
 quit()
