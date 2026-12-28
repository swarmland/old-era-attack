extends SceneTree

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
 var world=game.world
 var sim=game.sim
 var mage=sim.u[2]
 mage.p=Vector2(-1.4,-6.)
 game.camera(.016)
 world.render(sim,2,.016)
 var actor=world.models[2]
 var tex=world.kit.tree0.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
 check(tex.has(Vector2.ONE) and tex.has(Vector2(-1,-1)),"Canopy and bark share the visible mesh")
 for key in ["copper2","coppice2"]:
  var foliage=world.kit[key].surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
  check(foliage.has(Vector2.ONE) and foliage.has(Vector2(-1,-1)),key+" has leaf UVs and bark")
 var bridge=world.kit.bridge2.get_aabb()
 check(bridge.size.x>9. and bridge.size.z<6.1,"Bridge spans the river within the lane")
 var town={}
 preload("res://landscape.gd").new().outer_wards(town)
 var outside=true
 for key in town:
  var bounds=world.kit[key].get_aabb()
  for chunk in town[key].values():
   for pose in chunk:
    var box=pose*bounds
    outside=outside and (box.end.x < -106. or box.position.x > 106.)
 check(town.size()==4 and outside,"All town meshes remain beyond playable ground")
 var cloth=world.kit.wizard0.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
 check(cloth.has(Vector2.RIGHT) and cloth.has(Vector2.ZERO),"Embroidered cape stays attached to torso")
 check(not world.champion or not world.champion.visible,"Showcase is hidden in play")
 check(actor.legs.size()==2 and actor.arms.size()==2,"Wizard has four independently posed limbs")
 check(actor.knees.size()==2,"Wizard shins rotate around two knee pivots")
 var flex=0.
 var rippled=false
 for i in 30:
  mage.p.x+=.046
  game.camera(.016)
  world.render(sim,2,.016)
  rippled=rippled or not world.impacts.wakes.is_empty()
  flex=maxf(flex,maxf(actor.knees[0].rotation.x,actor.knees[1].rotation.x))
 check(flex>.55,"Recovering leg bends during a stride")
 check(actor.legs[0].rotation.x*actor.legs[1].rotation.x<0.,"Legs alternate while moving")
 check(actor.arms[0].rotation.x*actor.legs[0].rotation.x<0.,"Arm counters the leg on its side")
 # Cover an entire gait cycle regardless of the initial step phase.
 for i in 30:
  mage.p.x+=.046
  world.render(sim,2,.016)
  rippled=rippled or not world.impacts.wakes.is_empty()
 check(rippled,"Footfalls create ripples in the river")
 for i in 90:
  game.camera(.016)
  world.render(sim,2,.016)
 check(world.impacts.wakes.is_empty() and actor.pace<.01,"Stopping settles the gait and clears the wake")
 mage.cd[0]=5.
 for i in 8:
  game.camera(.016)
  world.render(sim,2,.016)
 check(actor.action>0. and actor.torso.rotation.y<-.06,"Casting winds up before release")
 for i in 15: world.render(sim,2,.016)
 check(actor.action>0. and actor.torso.rotation.y>.15,"Casting turns the torso")
 mage.p=Vector2(-31.,0.)
 game.camera(.016)
 world.render(sim,2,.016)
 check(actor.position==world.pos(mage.p) and world.impacts.wakes.is_empty(),"Recall snaps to land without trailing steps")
 var rider=sim.spawn("cavalry",0,Vector2(-24.,0.))
 world.render(sim,2,.016)
 var horse=world.models[rider.id]
 for i in 15:
  rider.p.x+=.075
  world.render(sim,2,.016)
 check(horse.hind.size()==2 and horse.hind[0].rotation.x*horse.legs[0].rotation.x<0.,"Horse legs trot in diagonal pairs")
 check(horse.rider!=null and horse.rider.rotation.x>.02,"Rider leans with the trot")
 check_shooter(world)
 game.queue_free()
 await process_frame
 quit(1 if failed else 0)


func check_shooter(world):
 var rig=world.Gait.new()
 world.add_child(rig)
 rig.assemble(world,"shooter0",1)
 var state={k="shooter",lift=0.,duck=1.,wait=0.,hit=0.}
 rig.pose(state,Vector3.ZERO,.016,null)
 var level=true
 for foot in rig.feet:
  level=level and absf(foot.global_position.y-.201)<.001 and foot.global_basis.y.dot(Vector3.UP)>.999
 check(level,"Crouching keeps both feet level at their rest height")
 state.duck=0.
 state.lift=1.
 state.wait=.3
 check(not rig.pose(state,Vector3.FORWARD*.12,.016,null),"No airborne footfall")
 check(rig.arms[0].rotation==rig.arms[1].rotation and rig.recoil>0.,"Both hands follow the same firing motion")
 state.lift=0.
 check(rig.pose(state,Vector3.ZERO,.016,null),"Touchdown generates a footfall")
 for i in 4: rig.pose(state,Vector3.ZERO,.016,null)
 check(rig.torso.position.y<.84 and rig.knees[0].rotation.x>.7,"Knees compress on landing")
 for i in 35: rig.pose(state,Vector3.ZERO,.016,null)
 check(rig.landing==0. and rig.recoil<.001 and rig.knees[0].rotation.x<.01,"Landing and recoil settle at rest")
 rig.queue_free()
