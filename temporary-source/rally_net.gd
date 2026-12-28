extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 var slot=int(OS.get_cmdline_user_args()[0])
 if slot==0:
  var net=ENetMultiplayerPeer.new()
  net.set_bind_ip("127.0.0.1")
  if net.create_server(g.PORT,7)!=OK:
   push_error("Could not bind local test")
   quit(1)
   return
  g.multiplayer.multiplayer_peer=net
  g.mode="host"
  g.begin(0)
  g.sim.Bots.handoff(g.sim,0,true)
 else:
  g.pick=slot%4
  g.side=slot/4
  g.start("join")
 var sent=false
 var start=Time.get_ticks_msec()
 while Time.get_ticks_msec()-start<18000:
  await process_frame
  var m=g.sim
  if g.me<0 or m.humans.size()!=3: continue
  if slot==3 and not sent:
   g.issue(m.Bots.RALLY,Vector2(0,-15))
   sent=true
  if m.u[3].call_ready<=0: continue
  if slot==4 and not m.rallies[0].is_empty():
   push_error("Leaked rally")
   quit(1)
   return
  if (slot==4 and m.rallies[1].is_empty()) or (slot!=4 and m.rallies[0].has(3) and m.rallies[0][3].p==Vector2(0,-15)):
   print("PASS rally visibility slot ",slot)
   await create_timer(2. if slot==0 else 1.).timeout
   quit()
   return
 push_error("Local test timed out")
 quit(1)
