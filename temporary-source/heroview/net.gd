extends "res://test_comms.gd"
func run():
 var host=seat(0)
 var net=ENetMultiplayerPeer.new()
 net.set_bind_ip("127.0.0.1")
 if net.create_server(host.PORT,7)!=OK:
  push_error("Local server failed")
  quit(1)
  return
 host.multiplayer.multiplayer_peer=net
 host.start("solo")
 host.mode="host"
 var ally=seat(2)
 ally.address.text="127.0.0.1"
 ally.start("join")
 for i in 180:
  await process_frame
  if ally.me==2: break
 check(ally.me==2,"Wizard connected")
 if ally.me==2:
  var start=host.sim.u[2].p
  var goal=start+Vector2(5,0)
  ally.camera(.1)
  var click=InputEventMouseButton.new()
  click.button_index=MOUSE_BUTTON_LEFT
  click.pressed=true
  click.position=ally.world.cam.unproject_position(ally.world.pos(goal))
  ally._unhandled_input(click)
  for i in 180:
   await process_frame
   if ally.sim.u[2].p.distance_to(start)>1.: break
  check(host.sim.u[2].goal.distance_to(goal)<.02,"Host accepts ground destination")
  check(ally.sim.u[2].p.distance_to(start)>1.,"Wizard receives movement from host")
 ally.reset()
 host.reset()
 quit(int(errors>0))
