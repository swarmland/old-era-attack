extends Node3D
var g
func _ready(): play.call_deferred()
func snap(key):
 g.hud.queue_redraw()
 print("DRAW ",key)
 await RenderingServer.frame_post_draw
 JavaScriptBridge.get_interface("window").snap(key,Marshalls.raw_to_base64(get_viewport().get_texture().get_image().save_png_to_buffer()))
 await get_tree().process_frame
func play():
 g=load("res://main.tscn").instantiate()
 add_child(g)
 print("READY")
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.graphics_notice=0
 for role in [3,1,2]:
  if g.me>=0: g.reset()
  g.pick=role
  g.start("solo",false)
  g.address.hide()
  g.world.showcase(-1,0,0.,0)
  var m=g.sim
  for tick in 4:
   g.camera(.016)
   g.world.render(m,g.me,.016)
  m.clock=[0.,846.,1211.,633.][role]
  var t=1 if role==1 else 0
  m.crowns[t].fort.ready=true
  var fort=m.crowns[1-t].fort
  if role==3:
   m.u[fort.gate].hp=0.
   for guard in fort.watch: m.u[guard].hp=0.
   m.u[0].p=m.u[7].p
   m.hurt(m.u[0],m.u[7],999999.)
  else:
   var engine=m.spawn("siege",t,m.Fort.point(1-t,70))
   m.hurt(engine,m.u[fort.keep],9999)
  print("RESULT ",role," winner ",m.winner," king ",m.king_alive(1-t))
  g.play_effects()
  var ages=[0.,.45,1.85,2.5,4.8] if role==3 else ([.62,1.65,5.] if role==1 else [5.])
  for age in ages:
   g.elapsed=g.result_time+age
   g.camera(.016)
   g.world.render(m,g.me,.016)
   await snap(("t" if role==3 else "loss")+str(age) if role!=2 else "ending")
 g.queue_free()
 await get_tree().process_frame
 get_tree().quit()
