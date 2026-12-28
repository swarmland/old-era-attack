extends SceneTree

func _initialize(): run.call_deferred()
func run():
 Engine.max_fps=60
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.sound.muted=true
 var role=OS.get_cmdline_user_args()[0]
 var deadline=Time.get_ticks_msec()+60000
 if role=="server":
  var net=ENetMultiplayerPeer.new()
  net.set_bind_ip("127.0.0.1")
  if net.create_server(g.PORT,7)!=OK:
   quit(2)
   return
  g.multiplayer.multiplayer_peer=net
  g.start("solo")
  g.mode="host"
  print("Listening")
  var ready=false
  while Time.get_ticks_msec()<deadline:
   await process_frame
   if g.sim.humans.has(1): ready=true
   if ready and g.sim.humans.has(2) and g.sim.humans.has(4) and not g.sim.humans.has(1):
    if g.seats.tickets.has(1):
     push_error("Seat 1 was held after closing the client window")
     quit(3)
     return
    print("PASS guest window released seat")
    await create_timer(.75).timeout
    g.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
    print("Closing ",g.closing.size())
    var begin=Time.get_ticks_msec()
    while Time.get_ticks_msec()-begin<5000:
     await process_frame
     if g.closing.is_empty():
      print("Closed after ",Time.get_ticks_msec()-begin," ms")
      break
    break
 else:
  while not FileAccess.file_exists("res://.tmp/disconnect/available") and Time.get_ticks_msec()<deadline: await process_frame
  var id=int(role)
  g.pick=id%4
  g.side=id/4
  g.address.text="127.0.0.1"
  g.start("join")
  while Time.get_ticks_msec()<deadline:
   await process_frame
   if g.me!=id: continue
   if id==1:
    await create_timer(.5).timeout
    print("Guest closing")
    g.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
    await create_timer(5.).timeout
    break
   elif id==2:
    multiplayer_poll=false
    print("Guest stops polling")
    await create_timer(6.).timeout
    quit()
    return
   else:
    while Time.get_ticks_msec()<deadline and g.mode!="menu": await process_frame
    if g.status.contains("closed") and g.retry.ticket=="":
     print("PASS survivor received host window close")
     quit()
     return
    break
 push_error("Unexpected exit "+role+" "+g.status)
 quit(1)
