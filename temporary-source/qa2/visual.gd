extends SceneTree
var g
func _initialize(): run.call_deferred()
func screen(label):
 for j in 4:
  g._process(.05)
  await process_frame
  RenderingServer.force_draw(false)
 var img=root.get_texture().get_image()
 img.save_png("res://.tmp/qa2/"+label+".png")
 print("SCREEN ",label," ",img.get_size())
func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 await screen("menu")
 for role in 4:
  for race in g.sim.Loadouts.count(role):
   g.reset()
   g.side=race%2
   g.pick=role
   g.choose_lineage(race)
   g.start("solo",false)
   g.set_graphics((race+role)%4)
   g.graphics_notice=0
   if g.sim.Loadouts.lineage(g.sim,g.sim.u[g.me])!=race or g.sim.humans.size()!=1: print("BAD SEAT ",role,race)
   await screen("role%d-%d"%[role,race])
   if race==0:
    if role==3: g.squad_ui.next_worker(g)
    else: g.set_build(true)
    await screen("orders%d"%role)
    g.set_build(false)
    g.set_map(true)
    await screen("map%d"%role)
    g.set_map(false)
    g.set_roster(true)
    await screen("stats%d"%role)
 g.queue_free()
 await process_frame
 quit()
