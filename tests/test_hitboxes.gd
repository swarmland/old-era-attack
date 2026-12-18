extends "res://tests/suite.gd"

const Roster=preload("res://sim/roster.gd")
const Gear=preload("res://sim/arsenal.gd")
const Shooter=preload("res://sim/shooter.gd")
const Loadouts=preload("res://sim/loadouts.gd")
const Cmd=preload("res://sim/commands.gd")

func _initialize():
 run.call_deferred()

func aim_from(sim,shooter,target_world:Vector3):
 var origin=Vector3(shooter.p.x,Shooter.eye(shooter)+sim.Arcana.elevation(sim.crowns,shooter.p),shooter.p.y)
 shooter.aim=(target_world-origin).normalized()

func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=Roster.SHOOTER
 g.side=0
 g.choose_lineage(0)
 g.start("solo",false)
 g.address.hide()
 g.world.showcase(-1,0,0.,0)

 var sim=g.sim
 var world=g.world
 var shooter=sim.u[g.me]
 shooter.gold=Gear.PRICE[Gear.CARBINE]
 sim.command(shooter.id,Cmd.BUY_GUN+Gear.CARBINE,shooter.p)
 sim.command(shooter.id,Cmd.EQUIP+Gear.CARBINE,shooter.p)
 Shooter.step(shooter,.3,sim.clock)

 # Clear other units and keep shooter at origin looking +X.
 for b in sim.u.values():
  if b.id!=shooter.id: b.p=Vector2(-200,-200)
 shooter.p=Vector2.ZERO
 shooter.duck=0.
 shooter.crawl=0.
 shooter.prone=false
 shooter.lift=0.

 # Verify camera center ray matches authoritative shot origin & direction.
 g.yaw=-PI*.5
 g.pitch=.04
 g.camera(.016)
 var cam=world.cam
 var center=cam.get_viewport().get_visible_rect().size*.5
 var cam_dir=cam.project_ray_normal(center)
 var expected_dir=-Basis.from_euler(Vector3(g.pitch,g.yaw,0)).z
 var sim_start=Vector3(shooter.p.x,Shooter.eye(shooter)+sim.Arcana.elevation(sim.crowns,shooter.p),shooter.p.y)
 check(cam.position.distance_to(sim_start)<.001,"Camera origin matches authoritative shot start")
 check(cam_dir.distance_to(expected_dir)<.001,"Camera center ray matches authoritative aim vector")

 # Enable attacking enemy King for role 3 checks.
 sim.crowns[0].fort.ready=true
 sim.u[sim.crowns[1].fort.gate].hp=0
 for id in sim.crowns[1].fort.watch: sim.u[id].hp=0

 # Check all 4 hero roles x all lineages against their actual rendered head sockets.
 for role in 4:
  var foe=sim.u[Roster.slot(1,role)]
  # Put King inside enemy courtyard so Fort.permitted allows damage.
  if role==Roster.KING:
   shooter.p=sim.Fort.point(1,76.,0.)
   foe.p=sim.Fort.point(1,84.,0.)
   g.yaw=-PI*.5
  else:
   shooter.p=Vector2.ZERO
   foe.p=Vector2(6,0)
   g.yaw=-PI*.5
  foe.face=-PI*.5
  for race in Loadouts.count(role):
   if role==Roster.KING: sim.crowns[1].race=race
   else: foe.lineage=race
   foe.hp=foe.cap
   foe.duck=0.
   foe.crawl=0.
   foe.prone=false
   foe.lift=0.
   g.camera(.016)
   for step in 2:
    world.render(sim,g.me,.05)
    await process_frame
   var node=world.models[foe.id]
   var head_socket=node.head.global_position
   var label="%s race %d"%[Roster.ROLES[role],race]

   Gear.fill(shooter,Gear.CARBINE)
   var before=foe.hp
   aim_from(sim,shooter,head_socket+Vector3.UP*.08)
   sim.shoot(shooter)
   check(foe.hp<before and shooter.critical,"%s rendered head +.08 registers headshot"%label)

   before=foe.hp
   aim_from(sim,shooter,head_socket+Vector3.UP*.65)
   sim.shoot(shooter)
   check(foe.hp==before,"%s rendered head +.65 misses"%label)

   before=foe.hp
   aim_from(sim,shooter,head_socket+Vector3.DOWN*.55)
   sim.shoot(shooter)
   check(foe.hp<before and not shooter.critical,"%s rendered torso registers body hit"%label)

  foe.p=Vector2(-200,-200)

 # Check crouched, prone, and jumping Shooter across all 3 lineages against rendered head sockets.
 shooter.p=Vector2.ZERO
 var rival=sim.u[Roster.slot(1,Roster.SHOOTER)]
 rival.p=Vector2(6,0)
 rival.face=-PI*.5
 for race in 3:
  rival.lineage=race
  for posture in [["crouch",1.,0.,false,0.],["prone",0.,1.,true,0.],["jump",0.,0.,false,1.04]]:
   rival.hp=rival.cap
   rival.duck=posture[1]
   rival.crawl=posture[2]
   rival.prone=posture[3]
   rival.lift=posture[4]
   g.camera(.016)
   for step in 3:
    world.render(sim,g.me,.05)
    await process_frame
   var node=world.models[rival.id]
   var head_socket=node.head.global_position
   var label="shooter race %d %s"%[race,posture[0]]

   Gear.fill(shooter,Gear.CARBINE)
   var before=rival.hp
   aim_from(sim,shooter,head_socket+Vector3.UP*.08)
   sim.shoot(shooter)
   check(rival.hp<before and shooter.critical,"%s rendered head +.08 registers headshot"%label)

   before=rival.hp
   aim_from(sim,shooter,head_socket+Vector3.UP*.65)
   sim.shoot(shooter)
   check(rival.hp==before,"%s rendered head +.65 misses"%label)

 g.queue_free()
 await process_frame
 quit(1 if failures else 0)
