extends "res://test_comms.gd"
func run():
 var host=seat(0)
 var net=ENetMultiplayerPeer.new()
 net.set_bind_ip("127.0.0.1")
 if net.create_server(host.PORT,7)!=OK:
  quit(1)
  return
 host.multiplayer.multiplayer_peer=net
 host.start("solo",false)
 host.mode="host"
 var client=seat(2)
 client.choose_lineage(0)
 client.address.text="127.0.0.1"
 client.start("join")
 for i in 500:
  await process_frame
  if client.me==2: break
 if client.me!=2:
  quit(1)
  return
 var mage=host.sim.u[2]
 mage.p=Vector2(-29,-2)
 mage.goal=mage.p
 var p=Vector2(-25,-5)
 var target=host.sim.spawn("soldier",1,p)
 target.wait=100
 target.goal=p
 host.sim.give_order(1,0,p,true)
 client.issue(0,p)
 for i in 900:
  await process_frame
  if client.sim.u[2].spell.get("charge",0.)>0: break
 check(client.sim.u[2].spell.get("charge",0.)>0,"Host validates drain and replicates orb")
 client.issue(0,mage.p)
 for i in 300:
  await process_frame
  if not client.sim.u[2].spell: break
 check(not client.sim.u[2].spell and not mage.has("orb") and mage.cd[0]>0,"Q releases without a second cooldown")
 client.issue(3,p)
 for i in 1000:
  await process_frame
  if client.sim.crowns[0].has("summit"): break
 check(client.sim.crowns[0].has("summit"),"Mountain appears")
 client.issue(3,p)
 for i in 300:
  await process_frame
  if not client.sim.crowns[0].has("summit"): break
 check(not client.sim.crowns[0].has("summit") and mage.cd[3]>0,"Collapse reaches client")
 quit(errors)
