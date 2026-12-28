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
 var p=Vector2(-72.,-21.)
 ally.issue(m.Pop.BUILD,p)
 for i in 60:
  await process_frame
  if m.Pop.field_at(m,0,p): break
 check(m.Pop.field_at(m,0,p)!=null,"Client King places a farm on the host")
 var farmer=m.u[13]
 var field=m.Pop.field_at(m,0,Vector2(-67,17))
 farmer.p=field.p
 farmer.job=field.id
 field.crop=20
 m.Vale.work(m,farmer,.05,4.)
 host.send_state()
 for i in 60:
  await process_frame
  if ally.sim.u[13].cargo==20 and rival.sim.u[13].cargo==20: break
 check(ally.sim.u[13].cargo==20 and rival.sim.u[13].cargo==20,"Cargo replicates to both clients")
 farmer.p=farmer.drop
 m.Vale.work(m,farmer,.05,4.)
 host.send_state()
 for i in 60:
  await process_frame
  if ally.sim.crowns[0].town.delivered==20 and rival.sim.crowns[0].town.delivered==20: break
 for g in [ally,rival]:
  check(g.sim.crowns[0].town.food==80 and g.sim.u[13].cargo==0 and g.sim.Pop.field_at(g.sim,0,p)!=null,"Farm, castle food and delivery replicated")
 ally.reset()
 rival.reset()
 host.reset()
 await create_timer(.2).timeout
 quit(int(errors>0))
