extends SceneTree
var errors=0

func check(ok,msg):
 if ok: print("PASS ",msg)
 else:
  errors+=1
  push_error(msg)

func key(code,pressed=true,shift=false):
 var e=InputEventKey.new()
 e.keycode=code
 e.pressed=pressed
 e.shift_pressed=shift
 root.push_input(e)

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

func _initialize(): run.call_deferred()
func run():
 var clients=[]
 for i in 8:
  var g=seat(i)
  clients.append(g)
 var server=seat(0,true)
 if server.mode!="host":
  quit(1)
  return
 for g in clients: g.start("join")
 for i in 420:
  await process_frame
  if clients.all(func(g):return g.me>=0 and g.seq>4 and g.sim.humans.size()==8): break
 print("SLOTS ",clients.map(func(g):return [g.me,g.seq,g.status,g.sim.humans.size()]))
 check(server.peers.size()==8 and server.sim.humans.size()==8,"Server fills all eight seats")
 for i in 8:
  var g=clients[i]
  check(g.me==i and g.seq>4 and g.sim.humans.size()==8,"Roster "+str(i))
  check(g.sim.banks[1-i/4]==[0,0,0,0] and g.sim.u[(i+4)%8].get("hidden",false),"Hidden opponent "+str(i))
 if errors:
  quit(1)
  return
 var initial=clients.map(func(g):return g.seq)
 for i in 8: clients[i].comms.send("Seat "+str(i),false)
 for i in 200:
  await process_frame
  if clients.all(func(g):return g.comms.history.size()>=4) and server.sim.clock>4.: break
 for i in 8:
  var g=clients[i]
  check(g.seq>initial[i] and g.comms.history.size()==4 and g.comms.history.all(func(row):return row.slot/4==i/4),"Stream and team channel "+str(i))
 for g in clients: g.reset()
 for i in 100:
  await process_frame
  if not server.peers.size(): break
 check(server.peers.is_empty() and server.sim.humans.is_empty(),"Eight disconnects released")
 quit(int(errors>0))
