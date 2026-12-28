extends SceneTree
var g
var dest
func _initialize(): run.call_deferred()
func shot(key):
 g.hud.queue_redraw()
 await process_frame
 RenderingServer.force_draw(false)
 root.get_texture().get_image().save_png(dest+key+".png")
func run():
 dest="res://.tmp/clean/"+OS.get_cmdline_user_args()[0]+"/"
 RenderingServer.render_loop_enabled=false
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=3
 g.start("solo",false)
 g.graphics_notice=0
 for i in 5:
  g._process(.05)
  await process_frame
 await shot("start")
 var ui=g.squad_ui
 var k=g.sim.u[g.me]
 var center=k.p+Vector2(12,-7)
 for i in 3:
  var b=g.sim.spawn(["soldier","archer","cavalry"][i],0,center+Vector2(i*2,-i*1.4))
  ui.ids.append(b.id)
 ui.save_group(KEY_1)
 g.focus=center+Vector2(3,5)
 g.camera(.016)
 g._process(.05)
 await process_frame
 ui.context(g,center+Vector2(8,8),true)
 await shot("march")
 ui.next_worker(g)
 ui.save_group(KEY_2)
 g.focus=g.sim.Fort.point(0,82,-18)
 g.camera(.016)
 g.placement=g.Cmd.FARM
 g.marker=0.
 g.hud.draw.connect(show_site)
 await shot("farm")
 ui.place(g,g.focus)
 await shot("site")
 g.queue_free()
 await process_frame
 quit()


func show_site():
 if g.placement!=g.Cmd.FARM: return
 if Rect2(Vector2.ZERO,g.hud.size).has_point(g.hud.pointer): return
 g.hud.Field.Command.build_preview(g.hud,g.sim,g.sim.u[g.me],g.world.cam,g.hud.size*.5)
