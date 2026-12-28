extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=2
 g.choose_lineage(0)
 g.start("solo",false)
 var m=g.sim
 var a=m.u[g.me]
 a.p=Vector2(-28,1)
 a.goal=a.p
 g.hero_zoom=21.
 g.world.showcase(-1,0,0.,0)
 var q=a.p+Vector2(5,-6)
 var foe=m.u[4]
 foe.p=q
 var ally=m.u[0]
 ally.p=q+Vector2.RIGHT*3
 var siege=m.spawn("siege",1,q+Vector2(-4,3))
 for slot in [2,0,1,3,3]:
  a.mana=100.
  m.command(a.id,slot,q)
  print("CAST ",slot," ",a.spell)
  var mode=str(slot)
  if a.spell:
   m.clock=a.spell.ends-(10. if slot==0 else (.32 if slot==1 else 0.))
   m.resolve_strikes()
  else: mode="collapse"
  for j in 12:
   g.camera(.016)
   g.preview_spell()
   if slot==0: g.world.spell_preview.aim=a.p+Vector2.LEFT*5
   g.world.render(m,g.me,.016)
   m.effects.clear()
   g.hud.queue_redraw()
   await process_frame
   RenderingServer.force_draw(false)
  root.get_texture().get_image().save_png("res://.tmp/human-"+mode+".png")
  if slot==0: m.command(a.id,0,a.p)
  if slot==1:
   m.clock+=.4
   m.resolve_strikes()
 quit()
