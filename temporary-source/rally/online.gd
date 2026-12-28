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

func seat(slot):
 var branch=Node.new()
 root.add_child(branch,true)
 set_multiplayer(SceneMultiplayer.new(),branch.get_path())
 var g=load("res://main.tscn").instantiate()
 branch.add_child(g)
 g.pick=slot%4
 g.side=slot/4
 return g

func _initialize(): run.call_deferred()
func run():
 var host=seat(0)
 host.start("solo")
 var net=ENetMultiplayerPeer.new()
 net.set_bind_ip("127.0.0.1")
 if net.create_server(host.PORT,7)!=OK:
  push_error("Local server failed")
  quit(1)
  return
 host.multiplayer.multiplayer_peer=net
 host.start("solo")
 host.mode="host"
 var ally=seat(3)
 var rival=seat(4)
 ally.start("join")
 rival.start("join")
 for i in 150:
  await process_frame
  if ally.me==3 and rival.me==4: break
 check(ally.me==3 and rival.me==4,"Local clients connected")
 if errors and ally.me<0:
  quit(1)
  return
 host.set_process(false)
 var m=host.sim
 var p=Vector2(-23,33)
 ally.issue(12,p)
 for i in 60:
  await process_frame
  if m.rallies[0].has(3): break
 check(m.rallies[0].has(3),"King raid reached host")
 host.send_state()
 for i in 60:
  await process_frame
  if ally.sim.rallies[0].has(3): break
 var r=ally.sim.rallies[0].get(3,{})
 check(r.get("worker",-1)>=0 and r.title=="Water camp" and r.p==p,"Ally received reserved worker and objective")
 check(rival.sim.rallies[0].is_empty() and rival.sim.rallies[1].is_empty(),"Opponent received no orders")
 ally.reset()
 rival.reset()
 host.reset()
 await create_timer(.2).timeout
 quit(int(errors>0))
