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
 for role in [1,2,3]:
  if g.me>=0: g.reset()
  seed(761)
  g.pick=role
  g.start("solo",false)
  g.address.hide()
  g.world.showcase(-1,0,0.,0)
  g.hud.visible=false
  var m=g.sim
  var p=Vector2(35.,-1.25)
  g.focus=p
  g.zoom=21.
  g.pitch=-.114
  g.yaw=0.
  for i in [1,2,3]:
   m.u[i].p=p+[Vector2.ZERO,Vector2(0.,4.6),Vector2(-1.8,2.45),Vector2(-5.,3.)][i]
   m.u[i].goal=m.u[i].p
  for i in 8: m.spawn("soldier",0,Vector2(-54.,i))
  var a=m.spawn("soldier",0,p-Vector2(1.53,0.))
  var b=m.spawn("soldier",1,p+Vector2(1.53,0.))
  a.face=PI*.5
  b.face=-PI*.5
  var dt=1./60.
  var keys={5:"approach",88:"guard"}
  for j in range(-26,89):
   if j>=-12 and j<0:
    m.walk(a,b.p,dt,3.6)
    m.walk(b,a.p,dt,3.6)
   m.clock+=dt
   b.hit=maxf(0.,b.hit-dt)
   a.wait=maxf(0.,a.wait-dt)
   if j==0 or j==83:
    print("HIT ",a.p.distance_to(b.p)," range ",m.troop_stats(a)[2])
    m.basic_attack(a,b,m.troop_stats(a),false)
   g.camera(dt)
   g.world.render(m,g.me,dt)
   m.effects.clear()
   if j in keys:
    var actor=g.world.models[a.id]
    var victim=g.world.models[b.id]
    var sword=actor.champion_rig.equipment[0]
    var shield=victim.champion_rig.equipment[1]
    var tip=sword.global_transform*(Vector3.UP*sword.mesh.get_aabb().end.y)
    print("INSIDE ",shield.mesh.get_aabb().has_point(shield.to_local(tip)))
    print("PAIR ",role," ",j," ",a.p," ",b.p," hp ",b.hp," strike ",actor.strike," step ",victim.recovery_step," sparks ",g.world.impacts.sparks.visible_instance_count)
    await snap(["","first","hero","army"][role]+keys[j])
 g.queue_free()
 for i in 3: await get_tree().process_frame
 get_tree().quit()
