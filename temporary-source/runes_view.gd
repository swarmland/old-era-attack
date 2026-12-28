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
 var a=m.u[g.me]
 a.p=Vector2(-28,1)
 a.goal=a.p
 g.hero_zoom=19.
 g.world.showcase(-1,0,0.,0)
 var q=a.p+Vector2(4,-5)
 var foe=m.u[4]
 foe.p=q
 for race in [2,3]:
  a.lineage=race
  a.cd=[0.,0.,0.,0.]
  a.mana=100.
  m.command(a.id,3,q)
  print("R ",a.spell)
  m.clock=a.spell.ends
  m.resolve_strikes()
  m.effects.clear()
  if race==2:
   m.command(a.id,1,q)
   m.clock+=.48
  else:
   m.clock+=1.5
   m.resolve_strikes()
  for j in 12:
   g.camera(.016)
   g.preview_spell()
   g.world.render(m,g.me,.006)
   m.effects.clear()
   g.hud.queue_redraw()
   await process_frame
   RenderingServer.force_draw(false)
  root.get_texture().get_image().save_png("res://.tmp/runes-"+str(race)+".png")
  m.clock+=1.
  m.resolve_strikes()
  for b in m.u.values():
   if b.get("summoner",-1)==a.id: m.u.erase(b.id)
 quit()
