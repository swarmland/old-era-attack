extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var hall=load("res://.tmp/mix/hud.gd").new()
 root.add_child(hall)
 hall.size=Vector2(1440,900)
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 hall.game=g
 g.pick=0
 hall.menu()
 var file=FileAccess.open("res://.tmp/mix/hall.json",FileAccess.WRITE)
 file.store_string(JSON.stringify(hall.commands))
 file.close()
 g.start("solo",false)
 for role in 4:
  g.me=role
  var a=g.sim.u[role]
  g.focus=a.p
  g.camera(.1)
  g.world.render(g.sim,role,.016)
  hall.commands.clear()
  if role==2:
   a.mana=36.
   a.hp=a.cap*.68
   g.sim.u[0].hp=g.sim.u[0].cap*.21
  if role in [0,2]:
   a.level=9
   a.xp=64
   a.ranks=[3,2,3,1]
   a.points=0
  if role==3: hall.tools.page=hall.tools.TRAIN
  hall.Field.header(hall,g.sim,a)
  if role==3: hall.city.draw(hall,g.sim,a)
  else: hall.Field.belt(hall,g.sim,a)
  hall.Guide.compact_step(hall,g.sim,a)
  hall.atlas.draw()
  file=FileAccess.open("res://.tmp/mix/r%d.json"%role,FileAccess.WRITE)
  file.store_string(JSON.stringify(hall.commands))
  file.close()
 hall.free()
 g.queue_free()
 await process_frame
 await process_frame
 quit()
