extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.pick=2
 g.start("solo",false)
 g.world.showcase(-1,0,0.,0)
 var p=Vector2(27.,9.)
 var m=g.sim
 m.u[2].p=p
 m.u[2].goal=p
 var works=m.spawn("foundation",0,p+Vector2(-3,-2))
 works.blueprint="armory"
 works.duration=10.
 works.progress=.51
 var worker=m.spawn("villager",0,p+Vector2(-2.,.65))
 worker.directive={verb=g.RTS.BUILD,p=works.p,target=works.id}
 g.RTS.construct(m,worker,worker.directive,.016,2.)
 for i in 26:
  g.camera(.016)
  g.world.render(m,g.me,.016)
 var site=g.world.models[works.id]
 var scaffold=site.get_node("Scaffold")
 var actor=g.world.models[worker.id]
 print("scaffold ",scaffold.global_transform," worker ",scaffold.to_local(actor.global_position)," actor ",actor.global_transform)
 var tool=actor.champion_rig.equipment[0]
 print("tool ",scaffold.to_local(tool.global_position))
 g.queue_free()
 await process_frame
 quit()
