extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=2
 g.choose_lineage(1)
 g.start("solo",false)
 var m=g.sim
 var a=m.u[g.me]
 a.p=Vector2(-29,-2)
 a.goal=a.p
 g.hero_zoom=15.
 g.world.showcase(-1,0,0.,0)
 var q=a.p+Vector2(4,-3)
 for slot in [0,1,2,3]:
  a.mana=100.
  if slot==2: m.spawn("tree",2,a.p+Vector2(-4,1))
  m.command(a.id,slot,q)
  print("CAST ", slot," ",a.spell," ",m.notices)
  if not a.spell: continue
  m.clock=a.spell.ends-(2. if slot in [0,2] else 0.)
  m.resolve_strikes()
  for j in 20:
   g.camera(.016)
   g.preview_spell()
   g.world.render(m,g.me,.016)
   g.hud.queue_redraw()
   await process_frame
   RenderingServer.force_draw(false)
  root.get_texture().get_image().save_png("res://.tmp/elf-"+str(slot)+".png")
  m.Wizard.cancel(m,a)
 quit()
