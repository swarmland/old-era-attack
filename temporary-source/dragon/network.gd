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
 var ally=seat(1)
 var rival=seat(4)
 ally.start("join")
 rival.start("join")
 for i in 150:
  await process_frame
  if ally.me==1 and rival.me==4: break
 check(ally.me==1 and rival.me==4,"Local clients connected")
 if errors and ally.me<0:
  quit(1)
  return
 host.set_process(false)
 var m=host.sim
 m.clock=m.Dragon.WAKE
 m.Dragon.update(m)
 m.Dragon.provoke(m)
 host.send_state()
 for i in 50:
  await process_frame
  if ally.sim.raid.fight and rival.sim.raid.fight: break
 check(ally.sim.raid.brood.size()==2 and rival.sim.raid.brood.size()==2,"Both sides receive the raid")
 m.u[0].p=m.Dragon.DEN+Vector2.DOWN*5.
 m.hurt(m.u[0],m.u[m.raid.id],10000.)
 host.send_state()
 for i in 50:
  await process_frame
  if ally.sim.raid.owner==0 and rival.sim.raid.owner==0: break
 for g in [ally,rival]:
  check(g.sim.raid.owner==0 and g.sim.raid.until==1500. and g.sim.banks==m.banks,"Client receives hoard, owner and expiry")
 ally.reset()
 rival.reset()
 host.reset()
 await create_timer(.2).timeout
 quit(int(errors>0))
