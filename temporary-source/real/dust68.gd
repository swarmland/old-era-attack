extends Node3D
var g
func _ready(): play.call_deferred()
func snap(key):
 await RenderingServer.frame_post_draw
 JavaScriptBridge.get_interface("window").snap(key,Marshalls.raw_to_base64(get_viewport().get_texture().get_image().save_png_to_buffer()))
 await get_tree().process_frame
func play():
 g=load("res://main.tscn").instantiate()
 add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=3
 g.start("solo",false)
 g.address.hide()
 g.world.showcase(-1,0,0.,0)
 g.hud.visible=true
 var m=g.sim
 var p=Vector2(36.,-5.)
 g.focus=p
 g.zoom=26.
 m.u[3].p=p+Vector2(-6.,4.)
 m.u[3].goal=m.u[3].p
 m.u[2].p=p+Vector2(-5.8,1.6)
 m.u[2].goal=m.u[2].p
 var horse=m.spawn("cavalry",1,p)
 var guard=m.spawn("soldier",1,p+Vector2(1.1,-1.4))
 var friend=m.spawn("soldier",0,p+Vector2(-2.65,-.1))
 var wing=m.spawn("archer",1,p+Vector2(3.8,-1.))
 for j in 3:
  var allied=m.spawn("soldier",0,p+Vector2(-4.,j*1.55-2.7))
  allied.face=PI*.5
  g.squad_ui.ids.append(allied.id)
 var accepted=g.RTS.order(m,3,g.squad_ui.ids,g.RTS.MARCH,p+Vector2(7.,-1.))
 print("MARCH ",accepted)
 for uid in g.squad_ui.ids: print("GOAL ",m.u[uid].directive.p)
 for troop in [horse,guard,friend,wing]:
  troop.face=-PI*.5 if troop.t==1 else PI*.5
 for i in 12:
  g.camera(.016)
  g.world.render(m,g.me,.016)
 m.u[2].ranks[1]=1
 m.command(2,1,horse.p)
 print("caster ",m.u[2].lineage," pending ",m.strikes.size()," horse ",horse.hp," soldier ",guard.hp)
 var times={0:"start",11:"windup",13:"burst",15:"reaction",18:"brace",23:"recover",32:"fight",49:"clash",79:"end"}
 for i in 80:
  if i>0:
   m.tick(g.TICK_SECONDS)
   g.camera(g.TICK_SECONDS)
   g.world.render(m,g.me,g.TICK_SECONDS)
   m.effects.clear()
  if i in [32,49]:
   print("TIME ",m.clock," horse ",horse.hp," soldier ",guard.hp," ally ",friend.hp," pending ",m.strikes.size())
   g.hud.queue_redraw()
   var ages=g.world.impacts.prints.map(func(step): return g.world.impacts.print_clock-step.start)
   print("PRINTS ",ages.size()," recent ",ages.filter(func(age): return age<.87).size())
   print("FX ",g.world.impacts.sparks.visible_instance_count," marks ",g.world.impacts.scars.size())
   var material=g.world.impacts.prints_mesh.mesh.surface_get_material(0)
   await snap(times[i])
   material.set_shader_parameter("suppress_dust",true)
   await snap(times[i]+"_off")
   material.set_shader_parameter("suppress_dust",false)
   await snap(times[i]+"_repeat")
   if i==49: break
 # Let deferred scene deletions and the renderer finish before WASM exits.
 g.queue_free()
 for i in 3:
  await get_tree().process_frame
  await RenderingServer.frame_post_draw
 get_tree().quit()
