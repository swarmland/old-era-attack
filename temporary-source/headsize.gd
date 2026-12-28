extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=2
 g.choose_lineage(2)
 g.start("solo",false)
 g.address.hide()
 var m=g.sim
 g.world.showcase(-1,0,0.,0)
 for i in 4:
  for id in [0,2,1]: m.u[id].lineage=mini(i,2) if id==1 else i
  g.camera(.016)
  g.world.render(m,g.me,.1)
  await process_frame
  for id in [0,2,1,3]:
   var n=g.world.models[id]
   print(n.name," ",id," ",i," ",n.head.global_position-n.global_position," ",n.scale," ",n.champion_rig.rotation)
 quit()
