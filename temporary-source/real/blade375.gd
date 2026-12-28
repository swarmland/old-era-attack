extends SceneTree
const Slope=preload("res://arcana_art.gd")

var failed=false
func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failed=true
  push_error(label)

func _initialize(): run.call_deferred()
func run():
 var game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.pick=2
 game.start("solo",false)
 for fps in [30,60,120]:
  for n in (range(36) if fps==60 else [0,1,4,6,8,11]):
   check_clash(game,n,fps)
   await process_frame
 quit(1 if failed else 0)
func check_clash(game,n,fps):
 game.reset()
 game.pick=1
 game.start("solo",false)
 var sim=game.sim
 var center=Vector2(35.,-1.25)
 var dt=1./fps
 game.focus=center
 game.zoom=21.
 for i in [1,2,3]:
  sim.u[i].p=center+[Vector2.ZERO,Vector2(0.,4.6),Vector2(-1.8,2.45),Vector2(-5.,3.)][i]
  sim.u[i].goal=sim.u[i].p
 for i in n: sim.spawn("soldier",0,Vector2(-54.,i))
 var a=sim.spawn("soldier",0,center-Vector2(1.53,0.))
 var b=sim.spawn("soldier",1,center+Vector2(1.53,0.))
 a.face=PI*.5
 b.face=-PI*.5
 var hp=b.hp
 var fx=game.world.impacts
 for tick in range(-roundi(.44*fps),roundi(2.2*fps)):
  var frame=tick if tick<fps else tick-roundi(1.38*fps)
  if tick>=-fps/5 and tick<0:
   sim.walk(a,b.p,dt,3.6)
   sim.walk(b,a.p,dt,3.6)
  sim.clock+=dt
  b.hit=maxf(0.,b.hit-dt)
  a.wait=maxf(0.,a.wait-dt)
  if frame==0:
   hp=b.hp
   sim.basic_attack(a,b,sim.troop_stats(a),false)
  game.camera(dt)
  game.world.render(sim,game.me,dt)
  sim.effects.clear()
  var defender=game.world.models[b.id]
  if frame==1:
   check(b.hp<hp and defender.contact_pending() and defender.recovery_step==0.,"Melee damage precedes the physical response")
   check(fx.trails.is_empty() and fx.reactions.size()==1 and fx.reactions[0].time<0.,"No projectile or early sparks during windup")
  if frame==ceili(.078*fps):
   var sword=game.world.models[a.id].champion_rig.equipment[0]
   var shield=defender.champion_rig.equipment[1]
   var tip=sword.global_transform*(Vector3.UP*sword.mesh.get_aabb().end.y)
   var target=shield.global_transform*shield.mesh.get_aabb().get_center()
   print("POSE ",n," ",defender.to_local(tip)," ",defender.to_local(target)," ",defender.champion_rig.shield_carry," ",defender.impact_depth," ",defender.pace," ",defender.hit_time)
   print("DUEL ",fps," ",n," ",frame," ",tip.distance_to(target)," ",shield.mesh.get_aabb().has_point(shield.to_local(tip)))
   check(tip.distance_to(target)<.15,"Sword reaches the shield on contact")
   check(shield.mesh.get_aabb().has_point(shield.to_local(tip)),"Blade tip stays in the shield bounds on approach and in guard")
   check(not defender.contact_pending() and fx.reactions.size()==1 and fx.reactions[0].time>=0.,"Sparks appear on contact")
  if n==0 and fps==60 and frame>=5 and frame<=15:
   var panel=defender.champion_rig.equipment[1]
   var boss=panel.global_transform*panel.mesh.get_aabb().get_center()
   print("BRACE ",tick," ",frame," ",boss.x," ",boss.y," ",defender.position.x," ",defender.recovery_step)
  if frame==roundi(.18*fps): check(defender.recovery_step>0.,"Defender yields after contact")
  if frame==roundi(.8*fps): check(defender.recovery_step==0. and fx.reactions.is_empty(),"Duel recovers cleanly")
