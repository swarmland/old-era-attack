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
 check(actor.ground_shadow!=null and actor.ground_shadow!=world.models[0].ground_shadow,"Each hero has independent foot contacts")
 var contact=actor.ground_shadow.get_shader_parameter("left_ankle")
 check(contact.is_finite() and contact.length()<1.,"Foot shadows follow the local rig at the ford")
 for material in world.foliage_materials:
  check(material.get_shader_parameter("hero_depth")>0.,"Foliage clears the follow camera")
 var tree=sim.spawn("tree",2,mage.p+Vector2.DOWN*2.)
 var rock=sim.spawn("mountain",2,mage.p+Vector2.DOWN*3.)
 world.render(sim,2,.5)
 var canopy=world.models[tree.id]
 check(canopy.visible and canopy.scale.y>.75 and world.models[rock.id].visible,"Resources between hero and camera stay visible at full size")
 game.look_at_map(Vector2(22,34))
 game.camera(.1)
 world.render(sim,2,.5)
 check(world.point(game.hud.size*.5).distance_to(game.focus)<2.,"Remote camera stays at the inspected location after rendering")
 game.following=true
 game.camera(.1)
 sim.u.erase(tree.id)
 sim.u.erase(rock.id)
 var opponent=sim.u[4]
 var original=opponent.p
 opponent.p=mage.p+Vector2.RIGHT*4
 world.render(sim,2,.5)
 var chest=world.cam.unproject_position(world.models[4].position+Vector3.UP*1.8)
 check(game.hero_destination(chest)==opponent.p,"Clicking the enemy torso selects its feet")
 opponent.p=original
 var tex=world.kit.tree0.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
 check(tex.has(Vector2.ONE) and tex.has(Vector2(-1,-1)),"Canopy and bark share the visible mesh")
 for key in ["copper2","coppice2"]:
  var foliage=world.kit[key].surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
  check(foliage.has(Vector2.ONE) and foliage.has(Vector2(-1,-1)),key+" has leaf UVs and bark")
 var bridge=world.kit.bridge2.get_aabb()
 check(bridge.size.x>9. and bridge.size.z<6.1,"Bridge spans the river within the lane")
 var land=world.ground.mesh.get_aabb()
 for team in 2:
  check(land.has_point(world.pos(sim.Fort.point(team,88.),-.1)),"Island terrain extends beneath city %d"%team)
 for key in world.FIGHTERS+world.MAGES+["king","shooter"]:
  for variant in ([0,2,4] if key in ["king","shooter"] else [0]):
   var name=key+str(variant)
   var vertices=0
   var corners=0
   for joint in ["","8","-1","1","-2","2","-5","5","-7","7"]:
    var part=world.kit[name+joint]
    vertices+=part.surface_get_array_len(0)
    corners+=part.surface_get_array_index_len(0)
   check(vertices>0 and vertices<corners and corners>0,name+" shares corners across all ten articulated meshes")
 var material=world.kit.wizard0.surface_get_material(0)
 for slot in ["wardrobe","portraits"]:
  check(material.get_shader_parameter(slot)!=null,"Character texture bound for "+slot)
 for team in 2:
  for race in 4:
   var heads=[world.MAGES[race]+str(team)]
   if race<3:
    for role in ["king","shooter"]: heads.append(role+str(race*2+team))
   for name in heads:
    var mask=world.kit[name+"8"].surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2]
    var found=false
    for tag in mask:
     if tag.y==-5.-race: found=true
    check(found,name+" has the correct face quadrant")
 for key in ["king0","shooter2","reaver0","tidecaller2"]:
  var draped=false
  for uv in world.kit[key].surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]:
   if uv.y>.12 and uv.x==0.: draped=true
  check(draped,key+" has flexible coat panels")
 var cloth=world.kit.wizard0.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
 check(cloth.has(Vector2.RIGHT) and cloth.has(Vector2.ZERO),"Embroidered cape stays attached to torso")
 check(not world.champion or not world.champion.visible,"Showcase is hidden in play")
 var model=actor.champion_rig
 check(model.bones.has("LeftUpLeg") and model.bones.has("RightUpLeg") and actor.arms.size()==2,"Wizard has four independently posed limbs")
 check(model.bones.has("LeftLeg") and model.bones.has("RightLeg"),"Wizard has both articulated knees")
 var has_hem=false
 for weight in cloth:
  if weight.y>.9 and weight.x==0.: has_hem=true
 check(has_hem,"Robe hem carries stride weights independently of cape wind")
 var flex=0.
 var alternate=false
 var counter=false
 var rippled=false
 for i in 30:
  mage.p.x+=.046
  game.camera(.016)
  world.render(sim,2,.016)
  rippled=rippled or not world.impacts.wakes.is_empty()
  flex=maxf(flex,maxf(angle(model,"RightLeg"),angle(model,"LeftLeg")))
  var right=swing(model,"RightUpLeg")
  alternate=alternate or right*swing(model,"LeftUpLeg")<-.01
  counter=counter or right*swing(model,"RightArm")<-.01
 check(model.mesh.skin!=null and model.rig!=world.models[4].champion_rig.rig,"Robe deformation is local to the wizard skeleton")
 check(flex>.55,"Recovering leg bends during a stride")
 check(alternate,"Legs alternate while moving")
 check(counter,"Arm counters the leg on its side")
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
 check(actor.action>0. and twist(model)<-.06,"Casting winds up before release")
 for i in 15: world.render(sim,2,.016)
 check(actor.action>0. and twist(model)>.15,"Casting turns the torso")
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
 var mount=horse.champion_rig.steed
 var front=mount.rig.get_bone_global_pose(mount.joints["frontFoot.L"]).origin.z-mount.rig.get_bone_global_rest(mount.joints["frontFoot.L"]).origin.z
 var back=mount.rig.get_bone_global_pose(mount.joints["rearFoot.L"]).origin.z-mount.rig.get_bone_global_rest(mount.joints["rearFoot.L"]).origin.z
 check(front*back<0.,"Horse legs trot in diagonal pairs")
 check(horse.rider!=null and horse.rider.rotation.x>.02,"Rider leans with the trot")
 check_channels(world)
 check_shooter(world)
 var clearance=INF
 for v in world.kit.bridge2.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
  if v.y>.1: clearance=minf(clearance,absf(v.z)*preload("res://landscape.gd").BRIDGE_SCALE)
 check(clearance>=world.Isles.HALF_DECK+.5,"Half a metre of clearance to every bridge fixture")
 game.begin(1)
 sim.u[1].p=Vector2.ZERO
 mage.p=Vector2(1.18,0)
 game.camera(.016)
 world.render(sim,1,.016)
 check(not actor.visible,"Friendly cloak clears the reticle at the recorded distance")
 var motion=InputEventMouseMotion.new()
 motion.relative=Vector2(-250,0)
 game._unhandled_input(motion)
 game.camera(.016)
 world.render(sim,1,.016)
 check(actor.visible,"Turning the mouse restores the off-axis ally")
 game.queue_free()
 await process_frame
 quit(1 if failed else 0)


func check_shooter(world):
 var rig=world.Gait.new()
 world.add_child(rig)
 rig.assemble(world,"shooter0",1)
 var model=rig.champion_rig
 var state={k="shooter",lift=0.,duck=1.,wait=0.,hit=0.}
 rig.pose(state,Vector3.ZERO,.016,null)
 var level=true
 for side in ["LeftFoot","RightFoot"]:
  var foot=model.bones[side]
  var pose=model.rig.get_bone_global_pose(foot)
  var rest=model.rig.get_bone_global_rest(foot)
  level=level and absf(pose.origin.y-rest.origin.y)<.015 and pose.basis.y.dot(rest.basis.y)>.999
 check(level,"Crouching keeps both feet level at their rest height")
 state.duck=0.
 state.lift=1.
 state.wait=.3
 check(not rig.pose(state,Vector3.FORWARD*.12,.016,null),"No airborne footfall")
 check(angle(model,"RightForeArm")>.3 and angle(model,"LeftForeArm")>.3 and rig.recoil>0.,"Both hands follow the same firing motion")
 state.lift=0.
 check(rig.pose(state,Vector3.ZERO,.016,null),"Touchdown generates a footfall")
 for i in 4: rig.pose(state,Vector3.ZERO,.016,null)
 check(model.rig.get_bone_pose_position(model.bones.Hips).y<model.rig.get_bone_rest(model.bones.Hips).origin.y-.04 and angle(model,"RightLeg")>.7,"Knees compress on landing")
 for i in 35: rig.pose(state,Vector3.ZERO,.016,null)
 check(rig.landing==0. and rig.recoil<.001 and angle(model,"RightLeg")<.01,"Landing and recoil settle at rest")
 rig.queue_free()

func angle(model,key):
 var id=model.bones[key]
 return model.rig.get_bone_pose_rotation(id).angle_to(model.rig.get_bone_rest(id).basis.get_rotation_quaternion())

func swing(model,key):
 var id=model.bones[key]
 return (model.rig.get_bone_global_pose(id).basis*model.bind[key].transposed()).get_euler().x

func twist(model):
 return (model.rig.get_bone_global_pose(model.bones.Spine2).basis*model.bind.Spine2.transposed()).get_euler().y

func check_channels(world):
 var rig=world.Gait.new()
 world.add_child(rig)
 rig.assemble(world,"wizard0",2)
 var state={k="wizard",hit=0.,wait=0.,spell={slot=3,duration=2.,ends=4.}}
 rig.pose(state,Vector3.ZERO,.016,null,2.)
 var start=rig.windup
 rig.pose(state,Vector3.ZERO,.016,null,3.)
 check(start<.35 and rig.windup>.8 and rig.strike==0.,"Mage lifts into a sustained cast")
 state.spell={}
 for i in 24: rig.pose(state,Vector3.ZERO,.016,null,3.1+i*.016)
 check(rig.windup<.01 and rig.strike==0.,"Canceled spells settle without an attack")
 state.spell={slot=0,duration=1.,ends=5.}
 rig.pose(state,Vector3.ZERO,.016,null,4.8)
 state.spell={}
 for i in 9: rig.pose(state,Vector3.ZERO,.016,null,5.+i*.016)
 check(rig.strike>.8 and not rig.channeling,"Completed spells release from the hold")
 rig.queue_free()
 var guard=world.Gait.new()
 world.add_child(guard)
 guard.assemble(world,"warrior0",0)
 state={k="warrior",hit=0.,wait=0.,guard_until=3.}
 for i in 12: guard.pose(state,Vector3.ZERO,.016,null,1.+i*.016)
 check(guard.guard_weight>.95,"Warrior braces behind a raised shield")
 for i in 20: guard.pose(state,Vector3.ZERO,.016,null,3.+i*.016)
 check(guard.guard_weight<.01,"Warrior releases the brace after guard expires")
 guard.queue_free()
