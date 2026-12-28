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
 client.choose_lineage(1)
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
 client.issue(1,p,PackedVector2Array([p+Vector2(-5,-5),p+Vector2(6,-4),p+Vector2(0,5)]))
 for i in 500:
  await process_frame
  if client.sim.u[2].spell: break
 check(client.sim.u[2].spell.get("outline",[]).size()==3,"Triangle reaches server and replicates")
 for i in 1500:
  await process_frame
  if client.sim.has(0,"vine"): break
 check(client.sim.has(0,"vine"),"Vines replicate")
 var trees=client.sim.Wizard.Forest.forest(client.sim,p)
 check(trees.any(func(b):return b.has("sapling")),"New wood reaches player")
 client.issue(3,p)
 for i in 1000:
  await process_frame
  if client.sim.has(0,"treant"): break
 check(client.sim.has(0,"treant"),"Treants reach player")
 quit(errors)
