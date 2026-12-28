extends SceneTree
const Slope=preload("res://render/arcana_art.gd")
var failed=false
func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failed=true
  push_error(label)

func _initialize(): run.call_deferred()
func check_fall_clearance(actor,id,start,end):
 var rig=actor.champion_rig
 var lowest=INF
 var travel=0.
 var last=Vector3.INF
 for tick in range(start,end+1):
  actor.fall(id,tick*.01)
  for joint in ["LeftToeBase","RightToeBase","LeftFoot","RightFoot"]:
   var boot=rig.transform*rig.rig.get_bone_global_pose(rig.bones[joint]).origin
   lowest=minf(lowest,boot.y)
  var hip=rig.transform*rig.rig.get_bone_pose_position(rig.bones.Hips)
  if last.is_finite(): travel=maxf(travel,last.distance_to(hip))
  last=hip
 var role="Rider" if rig.steed else "Infantry"
 print(role," fall min joint ",lowest," max hip step ",travel)
 check(lowest>=.04,role+" boot joints stay above the local floor throughout the fall")
 check(travel<.13,role+" moves continuously during the descent")

func check_rank_spacing(world):
 var ridge=Slope.new()
 ridge.crowns=[{summit={p=Vector2.ZERO}}]
 var sight=preload("res://sim/sight.gd").new()
 var ranks=world.formation
 var unit={id=24,p=Vector2(-3.5,0.),face=PI*.5}
 var horse={k="scout",hp=100.,t=1,p=Vector2(-1.5,0.)}
 ranks.index_saddles([horse],0,sight,ridge.crowns)
 check(ranks.saddles.is_empty(),"Unseen cavalry cannot influence visible infantry")
 horse.t=0
 ranks.index_saddles([horse],0,sight,ridge.crowns)
 check(ranks.file_room(unit.p,Vector2.RIGHT).x<-.8,"A rider in the next cell leaves room for its tail")
 check(ranks.file_room(unit.p,Vector2.LEFT)==Vector2.ZERO,"A soldier facing away keeps the line")
 var actor=preload("res://render/gait.gd").new()
 var origin=Vector3(unit.p.x,ridge.height(unit.p),unit.p.y)
 actor.position=origin
 for frame in 32:
  actor.clear_stumble()
  ranks.spread(actor,unit,ridge,false,.016)
 var foot=Vector2(actor.position.x,actor.position.z)
 check(foot.x<unit.p.x-.4 and foot.distance_to(unit.p)<.661,"Hillside clearance stays within one step")
 check(absf(actor.position.y-ridge.height(foot))<.0001,"The stance follows the surface under the displayed feet")
 actor.recovery_step=.4
 actor.catch_weight(ridge,false)
 actor.clear_stumble()
 check(actor.position.is_equal_approx(origin) and unit.p==Vector2(-3.5,0.),"Recoil and spacing clear together without moving the simulation")
 actor.recovery_step=0.
 var muzzle=Vector2(-.44,0.)
 ranks.spread(actor,unit,ridge,true,.4,muzzle)
 check((actor.footing+muzzle).length()<=.511,"Mounted stance and hero clearance share a half-metre budget")
 actor.clear_stumble()
 actor.pace=1.
 var flank=ranks.file_room(horse.p,Vector2.RIGHT,true,[horse.p+Vector2(.3,.52)])
 check(flank.y<-.48,"Moving cavalry make room for a visible hero at the flank")
 check(ranks.file_room(horse.p,Vector2.RIGHT,true)==Vector2.ZERO,"A horse never repels itself")
 ranks.spread(actor,unit,ridge,true,.4)
 check(actor.footing.x<-.3,"A following rider leaves room for the saddle ahead during a march")
 actor.clear_stumble()
 horse.p=Vector2(5.,0.)
 ranks.index_saddles([horse],0,sight,ridge.crowns)
 ranks.spread(actor,unit,ridge,true,.4)
 check(actor.footing==Vector2.ZERO and actor.position.is_equal_approx(origin),"An open march releases the idle stance")
 var file=[]
 for i in 4: file.append({k="cavalry",hp=100.,t=0,p=Vector2(0.,i*1.87)})
 ranks.index_saddles(file,0,sight,ridge.crowns)
 check(ranks.turn_room(file[1].p)==0. and ranks.turn_room(Vector2(5.,0.))==1.,"A close file prevents an idle turn into another rider")
 var last=-INF
 var opens=true
 for rider in file:
  var room=ranks.file_room(rider.p,Vector2(.447,-.894),true,[],1.)
  opens=opens and room.y-last>.3 and room.length()<=.511
  last=room.y
 check(opens,"A turning file opens each gap within half a metre of the simulated centre")
 var heading=Vector2(1.,-2.).normalized()
 var previous=-INF
 for rider in file:
  var delta=ranks.file_room(rider.p,heading,true,[],0.)
  var across=(rider.p+delta).dot(-heading.orthogonal())
  check(across-previous>1.1 and absf(delta.dot(heading))<.001,"Diagonal files maintain shoulder clearance without changing stride")
  previous=across
 check(ranks.file_room(file[1].p,Vector2.RIGHT,true,[],1.)==Vector2.ZERO,"A line abreast keeps its lateral spacing")
 var mine={k="mountain",hp=1.,p=Vector2(2.45,0.),r=1.45}
 ranks.index_saddles([horse,mine],0,sight,ridge.crowns)
 var clear=ranks.clear_rocks(Vector2.ZERO,PI*.5,1.,Vector2.ZERO)
 check(clear.x<-.39 and absf(clear.y)<.001,"Reserve space for the muzzle at a rock face")
 mine.hp=0.
 ranks.index_saddles([horse,mine],0,sight,ridge.crowns)
 check(ranks.rocks.is_empty(),"A depleted mine releases the stance")
 ranks.index_saddles([horse],0,sight,[])
 check(ranks.saddles.is_empty(),"Summit expiry frees all formation cells")
 actor.free()

func run():
 var game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.pick=2
 game.start("solo",false)
 var world=game.world
 check_rank_spacing(world)
 var sim=game.sim
 var mage=sim.u[2]
 mage.p=Vector2(-1.4,-6.)
 game.camera(.016)
 world.render(sim,2,.016)
 var actor=world.models[2]
 check(actor.ground_shadow!=null and actor.ground_shadow!=world.models[0].ground_shadow,"Each hero has independent foot contacts")
 var head=world.cam.unproject_position(actor.position+Vector3.UP*1.82*actor.scale.y)
 var feet=world.cam.unproject_position(actor.position)
 var coverage=feet.distance_to(head)/world.cam.get_viewport().get_visible_rect().size.y
 var height=world.cam.get_viewport().get_visible_rect().size.y
 print("Hero coverage ",coverage," head ",head.y/height," feet ",feet.y/height)
 check(coverage>.24 and coverage<.29,"Default framing gives the hero about a quarter of the view")
 check(head.y/height>.37 and feet.y/height<.76,"Follow framing leaves space for approaching troops and the HUD")
 check(actor.scale.y<1.2,"Human hero scale stays near ordinary infantry")
 var contact=actor.ground_shadow.get_shader_parameter("left_ankle")
 check(contact.is_finite() and contact.length()<1.,"Foot shadows follow the local rig at the ford")
 check_ground_contact(actor,mage,world.impacts)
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
 check(world.point(game.hud.size*.5).distance_to(game.focus)<.75,"Remote camera stays at the inspected location after rendering")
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
 var wardrobe=material.get_shader_parameter("wardrobe")
 check(wardrobe!=null and wardrobe.get_layers()==4,"Character material includes the portrait layer")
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
 # Sample a full running stride including the acceleration from rest.
 for i in 70:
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
 var mount=horse.champion_rig.steed
 var opposed=0
 var crossed=false
 for i in 15:
  rider.p.x+=.075
  world.render(sim,2,.016)
  var front=mount.rig.get_bone_global_pose(mount.joints["frontFoot.L"]).origin.z-mount.rig.get_bone_global_rest(mount.joints["frontFoot.L"]).origin.z
  var back=mount.rig.get_bone_global_pose(mount.joints["rearFoot.L"]).origin.z-mount.rig.get_bone_global_rest(mount.joints["rearFoot.L"]).origin.z
  # At the crossover the two feet can be within a centimetre of rest.
  # Check every extended pose instead of depending on the final phase.
  if maxf(absf(front),absf(back))>.04:
   crossed=crossed or front*back>=0.
   opposed+=1
 check(not crossed and opposed>=10,"Horse legs trot in diagonal pairs")
 check(horse.rider!=null and horse.rider.rotation.x>.02,"Rider leans with the trot")
 var standing_mount=mount.transform
 world.impacts.reactions.clear()
 sim.hurt(sim.u[4],rider,rider.cap*10.)
 world.render(sim,2,.016)
 check(horse.collapse!=null and mount.transform.is_equal_approx(standing_mount),"Mounted fall starts at the animated pose")
 check(world.impacts.reactions.size()==1 and world.impacts.reactions[0].style==3,"A confirmed mounted fall gets one contact burst")
 var glints=world.impacts.sparks.mesh.surface_get_material(0)
 check(glints.render_priority>world.impacts.cloud.mesh.surface_get_material(0).render_priority,"Contact glints composite after the spell plume")
 check(mount.body.material_overlay==world.flash,"Mounted defeat retains the initial contact flash")
 check(not world.models.has(rider.id),"Local defeated rider is not recreated beneath the fall")
 var departure=world.departures.back()
 check(horse.team==rider.t,"Confirmed falls retain the visible troop team")
 check(departure.age==0. and horse.previous_cap==rider.cap and horse.previous_hp>0.,"A visible fall retains the last displayed mounted health")
 var hind=mount.transform*mount.rear_pivot
 var fore=mount.transform*mount.fore_pair
 var saddle=horse.rider.transform*horse.rider.rig.get_bone_pose_position(horse.rider.bones.Hips)
 sim.clock+=.15
 world.render(sim,2,.016)
 check((mount.transform*mount.rear_pivot).distance_to(hind)<.005,"The rear pivots around planted hind feet")
 check((mount.transform*mount.fore_pair).y>fore.y+.58,"The front pair lifts clear before the roll")
 var raised=horse.rider.transform*horse.rider.rig.get_bone_pose_position(horse.rider.bones.Hips)
 check(is_equal_approx(departure.age,.15),"The final health interval follows the rendered fall clock")
 check(absf(raised.x-saddle.x)>.32,"Rider shifts out of the saddle before the mount starts to roll")
 check(raised.z<saddle.z-.55 and raised.x*raised.x<.3,"The rider travels with the saddle before separating")
 check_fall_clearance(horse,rider.id,16,86)
 sim.clock+=.71
 world.render(sim,2,.016)
 var barrel=mount.transform*Vector3.UP*1.14
 var seat=horse.rider.transform*horse.rider.rig.get_bone_pose_position(horse.rider.bones.Hips)
 check(mount.body.material_overlay==null,"The landing clears the contact flash")
 check(absf(mount.rotation.z)>1.3 and barrel.y>.28 and barrel.y<.5,"Mount settles on its side")
 check(absf(seat.x-barrel.x)>1.3 and seat.y<.28,"Rider lands separately on the ground")
 sim.clock+=1.24
 world.render(sim,2,.016)
 check(not horse.is_queued_for_deletion() and horse.position.y==0.,"Defeated mount remains above the ground after landing")
 world.formation.start()
 world.formation.landing_contacts(horse)
 check(world.formation.contact_count==2,"Rider and horse have independent contact shadows")
 var sidestep=world.Gait.new()
 var center=horse.transform*barrel
 var origin=Vector3(center.x,0.,center.z)
 sidestep.position=origin
 for i in 7:
  sidestep.clear_stumble()
  world.formation.avoid_mount(sidestep,world.arcana,.05)
 check(sidestep.position.distance_to(origin)>.6 and sidestep.position.distance_to(origin)<.84,"Infantry steer clear of a fallen mount within a bounded step")
 sidestep.clear_stumble()
 check(sidestep.position.is_equal_approx(origin),"A sidestep never changes the next stride origin")
 world.formation.start()
 world.formation.avoid_mount(sidestep,world.arcana,.3)
 check(sidestep.sidestep.is_zero_approx() and sidestep.position.is_equal_approx(origin),"Clearing the formation releases the sidestep")
 sidestep.free()
 sim.clock+=3.5
 world.render(sim,2,.016)
 check(horse.is_queued_for_deletion(),"Fallen mount and rider retire together")
 var foot=sim.spawn("soldier",1,mage.p+Vector2(1.,-2.))
 world.render(sim,2,.016)
 var soldier=world.models[foot.id]
 sim.hurt(mage,foot,foot.cap*10.)
 world.render(sim,2,.016)
 var support="LeftArm" if soldier.collapse.side>0. else "RightArm"
 var arm=soldier.champion_rig.bones[support]
 var held=soldier.champion_rig.rig.get_bone_pose_rotation(arm)
 var spine=soldier.champion_rig.bones.Spine
 var before=soldier.champion_rig.rig.get_bone_pose_rotation(spine)
 sim.clock+=.085
 world.render(sim,2,.016)
 var recoil=soldier.champion_rig.rig.get_bone_pose_rotation(spine)
 check(before.angle_to(recoil)>.21,"Infantry recoil through the spine before settling")
 var hand=soldier.champion_rig.rig.get_bone_pose_rotation(arm)
 check(hand.angle_to(held)>.18,"Infantry reach out during the first weight transfer")
 soldier.fall(foot.id,.085*1.36)
 var replay=soldier.champion_rig.rig.get_bone_pose_rotation(arm)
 check(hand.is_equal_approx(replay),"Sampling the same fall twice does not accumulate arm rotation")
 check_fall_clearance(soldier,foot.id,12,100)
 sim.clock+=3.265
 world.render(sim,2,.016)
 check(is_instance_valid(soldier) and not soldier.is_queued_for_deletion() and soldier.collapse.settled,"Fallen infantry remain through the nearby aftermath")
 world.formation.start()
 world.formation.fallen_contact(soldier,1.)
 check(world.formation.contact_count==1,"A settled soldier receives a prone contact")
 sim.clock+=2.25
 world.render(sim,2,.016)
 check(soldier.is_queued_for_deletion(),"Infantry leave within the bounded aftermath interval")
 check_reactions(world,mage)
 check_channels(world)
 check_company(world)
 check_shooter(world)
 var clearance=INF
 for v in world.kit.bridge2.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
  if v.y>.1: clearance=minf(clearance,absf(v.z)*preload("res://render/landscape.gd").BRIDGE_SCALE)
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
 sim.u[1].scope=true
 game.camera(.016)
 check(world.cam.fov>54. and world.cam.fov<75.,"First person eases into zoom")
 sim.u[1].scope=false
 game.camera(.32)
 check(is_equal_approx(world.cam.fov,75.),"Field of view returns to the unzoomed lens")
 game.lens.last_height=.18
 game.camera(.016)
 check(game.lens.horizon_offset>0. and game.lens.horizon_offset<.12,"Small elevation changes settle below the step limit")
 game.lens.last_height=5.
 game.camera(.016)
 check(is_zero_approx(game.lens.horizon_offset),"Large elevation changes reset camera damping")
 check_first_person(world,sim)
 check_falls(game,actor)
 check_mounted_departure(game)
 check_clash(game)
 check_clash(game,6)
 check_clash(game,8)
 check_rank_framing(game)
 game.queue_free()
 await process_frame
 quit(1 if failed else 0)

# A sudden order used to sweep a planted hoof sideways by a third
# of a metre on the first frame. Measure the animated skeleton in world
# space so this catches both steering and terrain fitting regressions.
func check_mounted_departure(game):
 game.reset()
 game.pick=2
 game.start("solo",false)
 var sim=game.sim
 var start=Vector2(36.,2.)
 sim.u[game.me].p=start
 sim.u[game.me].goal=start
 game.focus=start
 var rider=sim.spawn("cavalry",0,start+Vector2(.35,-2.))
 sim.crowns[0].summit={p=start+Vector2(.35,-8.),ends=30.}
 var last=[]
 var peak=0.
 var dt=1./60.
 for frame in 70:
  sim.clock+=dt
  if frame>=40: sim.walk(rider,rider.p+Vector2(0.,-1.),dt,3.2)
  game.camera(dt)
  game.world.render(sim,game.me,dt)
  var mount=game.world.models[rider.id].champion_rig.steed
  var current=[]
  for i in 4:
   var foot=mount.rig.global_transform*mount.rig.get_bone_global_pose(mount.hooves[i]).origin
   if frame>=40: peak=maxf(peak,foot.distance_to(last[i]))
   current.append(foot)
  last=current
 check(peak>.03 and peak<.2,"Turning into a march keeps the first hoof arc under 20 cm per frame at 60 Hz")

 # Keep horizontal interpolation but follow the visible rock immediately.
 # A second troop exercises the unmounted path on the same frames.
 var soldier=sim.spawn("soldier",0,start+Vector2(-1.,-2.))
 for raised in [false,true,false]:
  if raised: sim.crowns[0].summit={p=start+Vector2(.35,-6.),ends=30.}
  else: sim.crowns[0].erase("summit")
  game.camera(dt)
  game.world.render(sim,game.me,dt)
  for b in [rider,soldier,sim.u[game.me]]:
   var actor=game.world.models[b.id]
   var floor_y=game.world.arcana.height(Vector2(actor.position.x,actor.position.z))
   var allowed=.12 if raised and b==rider else .001
   check(absf(actor.position.y-floor_y)<allowed,b.k+" tracks summit change on first frame, raised "+str(raised))

func check_reactions(world,mage):
 var rig=world.Gait.new()
 world.add_child(rig)
 var troop={k="soldier",wait=.5}
 rig.initialized=true
 rig.update_action(troop,.016,0.)
 rig.update_action(troop,.078,.078)
 check(rig.strike>.99,"Contact peaks with the transient of the clash cue")
 rig.update_action(troop,.035,.113)
 check(rig.strike>.99,"Brief pose hold keeps the impact readable")
 rig.update_action(troop,.45,.563)
 check(rig.strike==0. and rig.action==0.,"Contact hold fits inside the original cycle")
 rig.assemble(world,"wizard0",2)
 var state={p=mage.p,k="wizard",hit=0.,wait=0.,hp=100.,cap=100.}
 var events=[[mage.p+Vector2.RIGHT,mage.p,Color.YELLOW,0.]]
 world.impacts.collect_blasts([[mage.p,Vector2(500.,500.),Color.ORANGE,3.],[mage.p,mage.p,Color.AQUAMARINE,2.],[mage.p,mage.p,Color.ORANGE,3.]],world.sight)
 check(world.impacts.nearby_blasts==[mage.p],"Only visible disruptive spells trigger a glance")
 rig.contact_reaction(state,events,world.sight)
 check(rig.impact_side>.99,"Side contact bends the body away")
 rig.contact_reaction(state,[[mage.p,mage.p+Vector2.RIGHT,Color.ORANGE,2.]],world.sight)
 check(rig.impact_side>.99,"Area impacts push away from a visible center")
 events[0][0]=Vector2(800.,800.)
 rig.contact_reaction(state,events,world.sight)
 check(rig.impact_side==0. and rig.impact_depth==1.,"Hidden origin produces a centered flinch")
 for i in 40: rig.pose(state,Vector3.BACK*.08,.016,null)
 state.hit=.13
 state.hp=97.
 rig.pose(state,Vector3.ZERO,.016,null)
 check(rig.damage_trail(97.)==100.,"Health bar remembers the exact lost interval")
 check(rig.damage_trail(103.)==103.,"Healing never shows a negative damage segment")
 var small=rig.impact_strength
 check(rig.inertia.z<-.15,"Stopping transfers the running weight")
 state.hit=0.
 for i in 90: rig.pose(state,Vector3.ZERO,.016,null)
 check(rig.damage_trail(97.)==97.,"The health trail clears after recovery")
 check(rig.inertia.length()<.001,"Braking settles at rest")
 state.hit=.13
 state.hp=72.
 rig.pose(state,Vector3.ZERO,.016,null)
 check(rig.last_loss==25.,"New hit readout excludes losses from earlier strikes")
 check(small<.76,"Minor damage stays below the stagger threshold")
 check(rig.impact_strength>small*2.,"Large health loss has a stronger reaction")
 rig.free()
 var actor=world.Gait.new()
 world.add_child(actor)
 actor.assemble(world,"soldier0",13)
 var job={k="soldier",hit=0.,wait=0.,hp=100.,cap=100.}
 actor.pose(job,Vector3.ZERO,.016,null)
 var model=actor.champion_rig
 var hip=model.bones.Hips
 var start=model.rig.get_bone_pose_position(hip)
 actor.impact_side=-1.
 actor.impact_depth=0.
 job.hp=64.
 job.hit=.13
 actor.pose(job,Vector3.ZERO,.016,null)
 actor.rotation.y=PI*.5
 job.hit=0.
 actor.pose(job,Vector3.ZERO,.196,null)
 check(actor.follow_rate()<6.,"A heavy reaction resists a new turn during the weight transfer")
 var shift=actor.basis*(model.rig.get_bone_pose_position(hip)-start)
 check(shift.x>.19 and absf(shift.z)<.01 and shift.y<-.16,"Turning infantry catch their weight away from the impact in world space")
 check(actor.buckle>.98 and shift.y<-.45,"A heavy hit sinks the hips into the support knee")
 check(actor.steering_rate(false)<1. and actor.steering_rate(true)<1.,"Heavy landings hold the facing through the impact")
 var home=actor.position
 actor.catch_weight(world.arcana,false)
 check(actor.position.x-home.x>.33 and absf(actor.position.z-home.z)<.01,"Stumble follows the world impulse through a turn")
 actor.clear_stumble()
 check(actor.position.is_equal_approx(home),"Motion interpolation starts from the undisturbed root")
 actor.pose(job,Vector3.ZERO,.52,null)
 check(actor.buckle==0. and actor.steering_rate(false)==17.,"Steering and body height recover after the catch")
 check(actor.follow_rate()==18.,"Recovered infantry resume their normal tracking rate")
 check(actor.recovery_step==0. and model.rig.get_bone_pose_position(hip).distance_to(start)<.001,"Recovery leaves the standing pose and root unchanged")
 actor.sidestep=Vector3(.77,0.,0.)
 var pivot=model.transform*model.rig.get_bone_pose_position(hip)
 actor.fall(13,0.)
 check((model.transform*model.rig.get_bone_pose_position(hip)).is_equal_approx(pivot),"An interrupted sidestep starts at the live hip position")
 actor.fall(13,.27)
 var tipped=model.transform*model.rig.get_bone_pose_position(hip)
 check(tipped.y<pivot.y-.3 and tipped.z<pivot.z-.4,"An interrupted step tips the body back over the heel")
 actor.free()

func check_first_person(world,sim):
 var s=sim.u[1]
 var start=s.p
 var view=world.view_model
 var body=world.models[1]
 var steps=[]
 var listen=func(hero): steps.append(hero.id)
 world.footstep.connect(listen)
 s.move=Vector2.RIGHT
 for frame in 68:
  s.p.x+=.088
  world.render(sim,1,.016)
 check(steps.size()>=2 and steps.all(func(id): return id==1),"First-person contacts belong to the local runner")
 check(world.pasture.pressed and world.pasture.heel.x<s.p.x,"Moving parts the grass along the recent path")
 check(view.stride>.8 and view.phase==body.phase,"Hand sway follows the hidden body's stride")
 world.eagle=true
 var phase=body.phase
 s.p.x+=.088
 world.render(sim,1,.016)
 check(not world.pasture.pressed,"Eagle view clears the hero trail")
 check(body.visible and absf(angle_difference(phase,body.phase))<.3,"Eagle view picks up mid-step")
 world.eagle=false
 for frame in 64: world.render(sim,1,.016)
 check(view.stride<.01 and absf(view.lateral)<.01,"Pushing against a wall settles the hands")
 steps.clear()
 s.p=start
 world.render(sim,1,.016)
 check(steps.is_empty(),"Teleport emits no contact")
 s.lift=.65
 for frame in 29:
  s.p.y+=.09
  world.render(sim,1,.016)
 check(steps.is_empty(),"Jumping over a stride emits no contact")
 s.lift=0.
 world.render(sim,1,.016)
 check(steps.size()==1 and body.landing>0.,"Landing contact and hand compression share a frame")
 world.footstep.disconnect(listen)
 s.p=start
 s.move=Vector2.ZERO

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
 for direction in [Vector3.RIGHT,Vector3.FORWARD,Vector3.LEFT]:
  state.duck=float(direction==Vector3.LEFT)
  var ankle=model.bones.LeftFoot
  var rest=model.rig.get_bone_global_rest(ankle).origin
  var first=0.
  var last=0.
  var lifted=0.
  var low=1.
  for i in 120:
   var contact=rig.pose(state,direction*.06,.016,null)
   if i<35: continue
   var delta=model.rig.get_bone_global_pose(ankle).origin-rest
   if contact:
    if sin(rig.phase)>0.: first=delta.dot(direction)
    else: last=delta.dot(direction)
   lifted=maxf(lifted,delta.y)
   low=minf(low,delta.y)
  check(first>.12 and last<-.12,"Foot plants ahead and trails behind during "+str(direction))
  check(lifted>.085 and low>-.025,"Recovering foot clears the floor during "+str(direction))
 var phase=rig.phase
 rig.pose(state,Vector3.UP,.016,null)
 check(rig.phase==phase,"Terrain height corrections do not trigger steps")
 state.lift=.8
 rig.pose(state,Vector3.RIGHT*.05,.016,null)
 rig.fall(1,.9)
 state.lift=0.
 check(not rig.pose(state,Vector3.ZERO,.016,null) and rig.landing==0.,"Revival clears an interrupted jump without a phantom footfall")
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
 var dance=preload("res://render/warrior_visual.gd").new()
 dance.setup(guard)
 guard.rotation.y=.81
 state.hp=100.
 state.guard_until=0.
 state.dance_until=8.
 var feet=[]
 var attached=true
 var stride=guard.champion_rig
 for frame in 121:
  var t=4.+frame/30.
  guard.pose(state,Vector3.ZERO,1./30.,null,t)
  dance.update(guard,state,t)
  if frame==0: check(absf(guard.rotation.y-.81)<.001,"Spin begins at current facing")
  if frame<120:
   for i in 2:
    var handle=dance.handles[i]
    var bone=stride.bones.RightHand if i==0 else stride.bones.LeftHand
    var palm=stride.rig.to_global(stride.rig.get_bone_global_pose(bone).origin)
    var end=handle.to_global(Vector3.DOWN*1.05)
    attached=attached and palm.distance_to(end)<.12
  if frame>=10 and frame<110:
   var diff=stride.rig.get_bone_global_pose(stride.bones.LeftFoot).origin.y-stride.rig.get_bone_global_pose(stride.bones.RightFoot).origin.y
   feet.append(diff)
 check(attached,"Both grips stay in contact through extension and recovery")
 check(feet.min()<-.09 and feet.max()>.09,"Warrior pivots on both feet during the spin")
 check(not dance.axes.visible and stride.equipment[0].visible,"Ordinary equipment returns on the final beat")
 guard.queue_free()

func check_shelter_stride(actor,kind):
 var model=actor.champion_rig
 var rig=model.rig
 var jump=0.
 var drift=0.
 var tilt=0.
 actor.pace=1.
 for i in 36:
  actor.phase=i*TAU/36.
  actor.startle=0.
  model.animate(actor,null,0.)
  var knees=[]
  var ankles=[]
  for side in ["Left","Right"]:
   knees.append(rig.get_bone_global_pose(model.bones[side+"Leg"]).origin)
   ankles.append(rig.get_bone_global_pose(model.bones[side+"Foot"]))
  for amount in [.002,.5,1.]:
   actor.startle=amount
   model.animate(actor,null,0.)
   for j in 2:
    var side=["Left","Right"][j]
    var foot=rig.get_bone_global_pose(model.bones[side+"Foot"])
    drift=maxf(drift,foot.origin.distance_to(ankles[j].origin))
    tilt=maxf(tilt,foot.basis.get_rotation_quaternion().angle_to(ankles[j].basis.get_rotation_quaternion()))
    if amount<.01:
     var knee=rig.get_bone_global_pose(model.bones[side+"Leg"]).origin
     jump=maxf(jump,knee.distance_to(knees[j]))
 check(jump<.01,kind+" keeps the animated knee plane when the running reflex starts")
 check(drift<.002 and tilt<.002,kind+" retains both ankle tracks through a running crouch")

func check_company(world):
 var dt=1./60.
 var king=world.Gait.new()
 world.add_child(king)
 king.assemble(world,"king0",3)
 var crown={k="king",hit=0.,wait=0.,captures=2}
 king.pose(crown,Vector3.ZERO,dt,null)
 var model=king.champion_rig
 var hand=model.bones.LeftHand
 var low=model.rig.get_bone_global_pose(hand).origin.y
 check(king.action==0.,"Loading an existing kingdom skips earlier captures")
 crown.captures+=1
 for tick in 25: king.pose(crown,Vector3.ZERO,dt,null)
 check(model.rig.get_bone_global_pose(hand).origin.y>low+.36,"King salutes a newly secured site")
 for tick in 56: king.pose(crown,Vector3.ZERO,dt,null)
 check(king.action==0. and king.position==Vector3.ZERO,"King settles in place without repeating the salute")
 king.last_site=Vector2.ZERO
 var near=[Vector2(4.,0.)]
 var crown_foot=model.rig.get_bone_global_pose(model.bones.LeftFoot).origin
 for i in 9:
  king.notice_blast(near if i==0 else [],1./60.)
  king.pose(crown,Vector3.ZERO,1./60.,null)
 check(model.rig.get_bone_global_pose(hand).origin.y>low+.27,"Bystander raises the free arm at a nearby blast")
 check(model.rig.get_bone_global_pose(model.bones.LeftFoot).origin.distance_to(crown_foot)<.001,"Startle leaves planted feet alone")
 king.notice_blast([],.24)
 check(king.glance>.9 and king.startle<.6,"The head turns towards the visible blast as the arm lowers")
 king.notice_blast([],2.)
 check(king.glance==0. and king.startle==0. and king.rotation.y==0.,"Looking back leaves no residual turn")
 king.notice_blast([Vector2(11.,0.)],.15)
 check(king.startle==0.,"Distant blasts leave bystanders undisturbed")
 king.free()
 for kind in ["soldier","archer"]:
  var soldier=world.Gait.new()
  world.add_child(soldier)
  soldier.assemble(world,kind+"0",15)
  var state={k=kind,hit=0.,wait=0.,hp=100.,cap=100.}
  soldier.pose(state,Vector3.ZERO,dt,null)
  var body=soldier.champion_rig
  var hip=body.bones.Hips
  var foot=body.bones.LeftFoot
  var standing=body.rig.get_bone_global_pose(hip).origin
  var plant=body.rig.get_bone_global_pose(foot)
  soldier.last_site=Vector2.ZERO
  soldier.notice_blast(near,.146)
  soldier.pose(state,Vector3.ZERO,dt,null)
  var crouch=body.rig.get_bone_global_pose(hip).origin
  var ankle=body.rig.get_bone_global_pose(foot)
  check(standing.y-crouch.y>.2 and state.hp==100.,kind+" ducks without simulated damage")
  check(ankle.origin.distance_to(plant.origin)<.01 and ankle.basis.is_equal_approx(plant.basis),kind+" keeps boot position and tilt during a nearby blast")
  soldier.notice_blast([],2.)
  soldier.pose(state,Vector3.ZERO,dt,null)
  check(body.rig.get_bone_global_pose(hip).origin.distance_to(standing)<.01,kind+" releases the crouch without drift")
  check_shelter_stride(soldier,kind)
  soldier.free()
 var worker=world.Gait.new()
 world.add_child(worker)
 worker.assemble(world,"villager0",9)
 var job={k="villager",hit=0.,wait=0.,directive={verb=preload("res://sim/rts.gd").BUILD}}
 var strokes=0
 for tick in 120:
  var before=worker.strike
  worker.pose(job,Vector3.ZERO,dt,null)
  if worker.strike>.85 and before<=.85: strokes+=1
 check(strokes>=2 and worker.champion_rig.equipment[0].visible,"Builder works with a mallet while on site")
 world.formation.start()
 world.formation.boot_contacts(worker,world.arcana)
 check(world.formation.boot_count==2,"Working builder plants both boots in the contact batch")
 var fx=world.impacts
 fx.hammer(worker)
 check(fx.shavings.size()==1,"A visible mallet sheds chips at contact")
 var head=worker.champion_rig.equipment[0].global_transform*Vector3(0.,.29,.13)
 check(head.is_equal_approx(fx.shavings[0].pose.origin),"Chips originate at the moving mallet head")
 for j in 20: fx.hammer(worker)
 check(fx.shavings.size()==12,"Simultaneous builders respect the chip budget")
 job.erase("directive")
 job.cargo=10
 for tick in 30: worker.pose(job,Vector3.BACK*.044,dt,null)
 check(worker.work==0. and worker.burden==1. and not worker.champion_rig.equipment[0].visible,"Delivery replaces building with a load-bearing gait")
 worker.free()
 for kind in ["soldier","cavalry","archer"]:
  var a=world.Gait.new()
  var b=world.Gait.new()
  world.add_child(a)
  world.add_child(b)
  var key=kind+"0"
  a.assemble(world,key,14)
  b.assemble(world,key,14)
  var state={k=kind,hit=0.,wait=0.}
  var batched=true
  var contacts=0
  for tick in 80:
   state.wait=.65 if tick==61 else maxf(0.,state.wait-dt)
   var delta=Vector3.BACK*.064
   a.pose(state,delta,dt,null)
   if tick<79:
    world.formation.start()
    batched=batched and world.formation.add(key,b,state,delta,dt)
    if world.formation.stride_contact: contacts+=1
   else: b.pose(state,delta,dt,null)
  check(contacts>=3 and contacts<10,kind+" retains stride timing while batched")
  world.formation.contact(b,kind=="cavalry")
  world.formation.finish()
  check(world.formation.contacts.visible_instance_count==1,kind+" retains ground contact during batching")
  var am=a.champion_rig
  var bm=b.champion_rig
  var ankle=am.bones.RightFoot
  check(batched and is_equal_approx(a.strike,b.strike) and a.action>0.,kind+" preserves attack timing across detail changes")
  check(am.rig.get_bone_global_pose(ankle).is_equal_approx(bm.rig.get_bone_global_pose(ankle)),kind+" feet match after a distant march")
  if am.steed:
   check(is_equal_approx(am.steed.bounce,bm.steed.bounce),"Rider and mount stay on the same beat")
   a.impact_strength=1.45
   a.hit_time=.18
   am.steed.trot(a,null)
   var mount=am.steed
   var back=mount.transform*mount.rear_pivot
   var front=mount.transform*mount.fore_pair
   check(front.y>back.y+.18 and absf(back.y)<.03,"Heavy hit lifts the forequarters around grounded rear hooves")
   a.hit_time=.65
   mount.trot(a,null)
   check(mount.rotation.is_zero_approx(),"Mount settles after impact without a permanent tilt")
   var slope=Slope.new()
   slope.crowns=[{summit={p=Vector2.ZERO}}]
   a.position=Vector3(4.,0.,4.)
   world.formation.align_mount(a,slope)
   var rig=am.steed.rig
   var stride_pose={}
   for leg in mount.hinges: stride_pose[leg]=rig.get_bone_pose_position(leg)
   am.steed.plant(a,slope)
   var joints=am.steed.planted.duplicate()
   var adjusted=0
   for leg in joints:
    if not rig.get_bone_pose_position(leg).is_equal_approx(stride_pose[leg]): adjusted+=1
   check(adjusted==4,"Each lower leg adjusts separately to the rock surface")
   am.steed.trot(a,null)
   var reset=true
   for leg in joints:
    reset=reset and rig.get_bone_pose_position(leg).is_equal_approx(stride_pose[leg])
   check(reset,"Terrain adjustments clear before the next stride")
   a.pace=0.
   mount.trot(a,null)
   mount.plant(a,slope)
   var batch=world.formation
   batch.start(slope.crowns)
   batch.contact(a,true)
   batch.hoof_contacts(a,slope)
   batch.finish()
   check(batch.hoof_count==4 and batch.contacts.visible_instance_count==5,"Four stationary hooves share the body contact batch")
   for i in 80: batch.hoof_contacts(a,slope)
   batch.contact(b,false)
   check(batch.hoof_count==batch.HOOF_LIMIT and batch.contact_count==batch.HOOF_LIMIT+2,"Detailed hoof contacts reserve room for infantry")
   batch.start()
   check(batch.hoof_count==0 and batch.contact_count==0,"Foot contacts reset with the visible formation")
   check_resting_mount(world,a,mount)
   check_rider_balance(world)
   a.melee_hit=true
   a.hit_time=.06
   mount.trot(a,null)
   check(mount.rise==0.,"Horse waits for sword contact before lifting its forelegs")
   a.hit_time=.24
   mount.trot(a,null)
   check(mount.rise>0.,"Horse transfers weight onto its rear legs after sword contact")
   a.melee_hit=false
   a.hit_time=.18
   mount.trot(a,null)
   batch.hoof_contacts(a,slope)
   check(batch.hoof_count<=2,"Raised forelegs leave no dark contact patch")
   state.hp=100.
   state.cap=100.
   batch.start()
   batch.add(key,b,state,Vector3.ZERO,.016)
   state.hp=64.
   state.hit=.13
   batch.start()
   batch.add(key,b,state,Vector3.ZERO,.016)
   state.hit=0.
   batch.start()
   batch.add(key,b,state,Vector3.ZERO,.19)
   check(b.recovery_step>.97,"Distant mount retains the stagger past the hit flash")
   b.pose(state,Vector3.ZERO,.016,null)
   check(bm.steed.rise>.95,"Switching to full detail keeps a rearing mount raised")
   batch.start()
   batch.add(key,b,state,Vector3.ZERO,.62)
   b.pose(state,Vector3.ZERO,.016,null)
   check(bm.steed.rise==0.,"Switching back after recovery cannot replay the hit")
  else: check_running_boots(world,kind)
  a.free()
  b.free()
 world.formation.start()
 world.formation.finish()
 check(world.formation.contacts.visible_instance_count==0,"Hidden troops leave no contact patches")

# Measure the actual skinned surface instead of assuming that the foot
# pivot marks the bottom of the shoe. Cache the weighted bind positions
# once for the placement sweep, independently of the solver's samples.
func shoe_vertices(mount,surface=0):
 var mesh=mount.body.mesh.surface_get_arrays(surface)
 var points=mesh[Mesh.ARRAY_VERTEX]
 var bones=mesh[Mesh.ARRAY_BONES]
 var weights=mesh[Mesh.ARRAY_WEIGHTS]
 var stride=int(bones.size()/points.size())
 var skin=mount.body.skin
 var joints=PackedInt32Array()
 for bind in skin.get_bind_count():
  var bone=mount.rig.find_bone(skin.get_bind_name(bind))
  joints.append(bone if bone>=0 else skin.get_bind_bone(bind))
 var shoes=[[],[],[],[]]
 for i in points.size():
  var slot=mount.hooves.find(joints[bones[i*stride]])
  if slot<0: continue
  var influences=[]
  for j in stride:
   var index=i*stride+j
   if weights[index]<.0001: continue
   var bind=bones[index]
   influences.append([joints[bind],skin.get_bind_pose(bind)*points[i],weights[index]])
  shoes[slot].append(influences)
 return shoes

func sole_gap(rig,vertices,terrain):
 var result=INF
 for vertex in vertices:
  var point=Vector3.ZERO
  for influence in vertex:
   point+=(rig.global_transform*rig.get_bone_global_pose(influence[0])*influence[1])*influence[2]
  result=minf(result,point.y-terrain.support(Vector2(point.x,point.z)))
 return result

func check_running_boots(world,kind):
 var actor=world.Gait.new()
 world.add_child(actor)
 actor.assemble(world,kind+"0",14)
 var model=actor.champion_rig
 var rig=model.rig
 var ids=[model.bones.LeftFoot,model.bones.RightFoot,model.bones.LeftToeBase,model.bones.RightToeBase]
 var vertices=[]
 var boots=[[],[]]
 for surface in model.mesh.mesh.get_surface_count():
  var groups=shoe_vertices({body=model.mesh,rig=rig,hooves=ids},surface)
  for i in 4:
   vertices.append_array(groups[i])
   boots[i%2].append_array(groups[i])
 var terrain=Slope.new()
 var batch=world.formation
 var low=INF
 var high=-INF
 var planted=0
 var single=0
 for i in 64:
  actor.phase=i*TAU/64.
  actor.pace=1.
  model.animate(actor,null,0.)
  var gap=sole_gap(rig,vertices,terrain)
  low=minf(low,gap)
  high=maxf(high,gap)
  if absf(gap)<.035: planted+=1
  batch.start()
  batch.boot_contacts(actor,terrain)
  if batch.boot_count==1: single+=1
 print("BOOT ",kind," ",low," ",high," planted ",planted," one contact ",single)
 check(low>-.026 and high>.035 and high<.12,kind+" keeps a short flight with no deep penetration")
 check(planted>=45,kind+" has one planted boot through most of the stride")
 check(single>=39,kind+" casting a single foot shadow follows alternating support")
 batch.start()
 actor.pace=0.
 model.animate(actor,null,0.)
 for i in 150: batch.boot_contacts(actor,terrain)
 batch.contact(actor,false)
 check(batch.boot_count==batch.BOOT_LIMIT and batch.contact_count==batch.BOOT_LIMIT+1,kind+" boot shadows leave room for body contacts")
 check_slope_boots(world,actor,boots)
 model.lead_step*=-1.
 check_slope_boots(world,actor,boots)
 check_crest_stride(world,actor,vertices)
 actor.free()

# Walk a complete cycle over a crest, including toe-off. Check the
# skinned mesh independently of the support points used by the solver.
func check_crest_stride(world,actor,vertices):
 var terrain=Slope.new()
 terrain.crowns=[{summit={p=Vector2.ZERO}}]
 terrain.show_fragments=true
 terrain.support_mesh=world.arcana.support_mesh
 var model=actor.champion_rig
 actor.pace=.73
 actor.travel=Vector3.BACK
 var worst=0.
 var total=0.
 for i in 48:
  actor.phase=TAU*i/48.
  var at=Vector2(.4,-1.6+2.1*i/48.)
  actor.position=Vector3(at.x,terrain.height(at),at.y)
  actor.rotation=Vector3.ZERO
  model.balance_grade(actor,terrain)
  model.animate(actor,null,0.)
  model.follow_ground(actor,terrain)
  var gap=absf(sole_gap(model.rig,vertices,terrain))
  worst=maxf(worst,gap)
  total+=gap
 print(model.style," crest stride mean ",total/48.," peak ",worst)
 check(worst<.05 and total/48.<.012,model.style+" keeps the supporting boot on the crest throughout a walking stride")

# Measure the actual weighted skin separately for the uphill and downhill
# legs. Checking the pair together would miss a suspended downhill heel.
func check_slope_boots(world,actor,boots):
 var terrain=Slope.new()
 terrain.crowns=[{summit={p=Vector2.ZERO}}]
 terrain.show_fragments=true
 terrain.support_mesh=world.arcana.support_mesh
 var model=actor.champion_rig
 var low=INF
 var high=-INF
 var paired=true
 var anchored=true
 for j in 40:
  var ray=Vector2.from_angle(j*TAU/40.)
  for distance in [3.,5.1,6.3,7.2,8.,9.4]:
   var site=ray*distance
   actor.position=Vector3(site.x,terrain.height(site),site.y)
   actor.rotation=Vector3(0.,j*1.203,0.)
   model.balance_grade(actor,terrain)
   model.animate(actor,null,0.)
   var hand=model.rig.get_bone_global_pose(model.bones.RightHand).origin
   var grip=model.equipment[0].position-hand
   model.follow_ground(actor,terrain)
   hand=model.rig.get_bone_global_pose(model.bones.RightHand).origin
   anchored=anchored and (model.equipment[0].position-hand).distance_to(grip)<.001
   paired=paired and model.sole_contacts.size()==2
   for boot in boots:
    var gap=sole_gap(model.rig,boot,terrain)
    low=minf(low,gap)
    high=maxf(high,gap)
 print("SLOPE ",model.style," 480 boots ",low," to ",high)
 check(low>-.05 and high<.05,model.style+" boots stay within five centimetres of the summit")
 check(paired and anchored,model.style+" retains two foot contacts and the held pose on a cross slope")
 # Both outer toes and the soldier heel can straddle a narrow lip.
 var stable=true
 for j in [1,9,58]:
  var at=Vector2.from_angle((j+.28)*TAU/144.)*8.75
  actor.position=Vector3(at.x,terrain.height(at),at.y)
  actor.rotation=Vector3(0.,j*2.39996+8.75*.43,0.)
  model.balance_grade(actor,terrain)
  model.animate(actor,null,0.)
  model.follow_ground(actor,terrain)
  for boot in boots:
   stable=stable and absf(sole_gap(model.rig,boot,terrain))<.05
 check(stable,model.style+" heel and outer toe stay supported on narrow rock edges")
 var placed=model.sole_contacts.duplicate()
 var pose=[]
 for name in ["LeftFoot","RightFoot","Hips"]:
  pose.append(model.rig.get_bone_global_pose(model.bones[name]))
 terrain.support_cache.clear()
 actor.breath_time+=.4
 model.animate(actor,null,0.)
 model.follow_ground(actor,terrain)
 var reused=terrain.support_cache.is_empty() and model.sole_contacts==placed
 for name in ["LeftFoot","RightFoot","Hips"]:
  reused=reused and model.rig.get_bone_global_pose(model.bones[name]).is_equal_approx(pose.pop_front())
 check(reused,model.style+" breathing reuses both planted legs and contact shadows")
 var toe=model.bones.LeftToeBase
 var prior=model.rig.get_bone_pose_rotation(toe)
 model.animate(actor,null,0.)
 model.rig.set_bone_pose_rotation(toe,prior*Quaternion(Vector3.RIGHT,.27))
 terrain.support_cache.clear()
 model.follow_ground(actor,terrain)
 check(not terrain.support_cache.is_empty(),model.style+" toe roll invalidates cached ankle support")
 model.rig.set_bone_pose_rotation(toe,prior)
 terrain.show_fragments=false
 model.animate(actor,null,0.)
 model.follow_ground(actor,terrain)
 terrain.show_fragments=true
 model.animate(actor,null,0.)
 model.follow_ground(actor,terrain)
 check(not terrain.support_cache.is_empty(),model.style+" a quality change resamples the visible ledges")
 terrain.support_cache.clear()
 model.animate(actor,null,0.)
 model.rig.set_bone_pose_position(model.bones.Hips,model.rig.get_bone_pose_position(model.bones.Hips)+Vector3.RIGHT*.08)
 model.follow_ground(actor,terrain)
 check(not terrain.support_cache.is_empty(),model.style+" a changed lower pose resamples both boots")
 model.animate(actor,null,0.)
 check(model.sole_contacts.is_empty(),model.style+" releases the contact positions before the next pose")

func check_mounted_guard(world):
 var actor=world.Gait.new()
 world.add_child(actor)
 actor.assemble(world,"cavalry0",14)
 actor.initialized=true
 var rider=actor.champion_rig
 var dt=1./120.
 for grade in [-.5,0.,.5]:
  actor.rotation=Vector3(grade,0.,0.)
  var blade=rider.equipment[0]
  var shield=rider.equipment[1]
  var troop={k="cavalry",wait=0.}
  actor.update_action(troop,dt,-1.)
  rider.animate(actor,null,0.)
  var neck=rider.steed.rig
  var poll=neck.get_bone_global_pose(rider.steed.joints.head)
  var sword_start=blade.global_transform
  var shield_start=shield.global_transform
  troop.wait=1.
  actor.update_action(troop,dt,-1.)
  rider.animate(actor,null,0.)
  check(blade.global_transform.is_equal_approx(sword_start) and shield.global_transform.is_equal_approx(shield_start),
   "Mounted attack starts at the current guard on grade "+str(grade))
  check(poll.is_equal_approx(neck.get_bone_global_pose(rider.steed.joints.head)),
   "Attack cue preserves the horse head pose on grade "+str(grade))
  troop.wait=0.
  for i in 66:
   actor.update_action(troop,dt,-1.)
   rider.animate(actor,null,0.)
   if i==9:
    check(actor.to_local(shield.global_position).x>.25 and actor.to_local(blade.global_position).x<-.25,
     "Both grips clear the mount centreline at contact on grade "+str(grade))
    check(actor.strike>.99 and blade.global_position.distance_to(sword_start.origin)>.15,
     "Mounted sword follows through at the clash cue on grade "+str(grade))
  check(blade.global_transform.is_equal_approx(sword_start) and shield.global_transform.is_equal_approx(shield_start),
   "Mounted recovery restores both grips on grade "+str(grade))
 actor.queue_free()

func check_rider_balance(world):
 check_mounted_guard(world)
 for fps in [30,60,120]:
  var angle=0.
  var peak=0.
  for frame in fps:
   var next=world.formation.mount_heading(angle,PI-.01,17.,1./fps)
   peak=maxf(peak,absf(next-angle)*fps)
   angle=next
  check(peak<=4.601 and absf(PI-.01-angle)<.001,"A mounted reversal stays bounded and settles at "+str(fps)+" Hz")
 var turn=world.formation.mount_heading(PI-.01,-PI+.01,17.,.016)
 check(turn>PI-.01 and turn<PI+.01,"A mount takes the short turn across the yaw seam")
 var actor=world.Gait.new()
 world.add_child(actor)
 actor.assemble(world,"cavalry0",14)
 var rider=actor.champion_rig
 var rig=rider.rig
 var pitch=0.
 var bank=0.
 var lean=0.
 var seat=Vector3.ZERO
 var drift=0.
 for slope in [0.,-.6,-.3,.3,.6]:
  for roll in [0.,-.29,.29]:
   actor.rotation=Vector3(slope,0.,roll)
   rider.animate(actor,null,0.)
   var hips=rig.global_transform*rig.get_bone_global_pose(rider.bones.Hips).origin
   var head=rig.global_transform*rig.get_bone_global_pose(rider.bones.Head)
   var local=actor.to_local(hips)
   if slope==0. and roll==0.: seat=local
   drift=maxf(drift,seat.distance_to(local))
   var gaze=(head.basis*rider.bind.Head.transposed()).orthonormalized().get_euler()
   pitch=maxf(pitch,absf(gaze.x))
   bank=maxf(bank,absf(gaze.z))
   lean=maxf(lean,(head.origin-hips).angle_to(Vector3.UP))
 print("Rider over 15 grades, head pitch ",pitch," roll ",bank," body lean ",lean," seat drift ",drift)
 check(pitch<.2 and bank<.2,"The mounted rider keeps the horizon in view on cross slopes")
 check(lean<.27 and drift<.001,"The spine balances over a planted seat")
 check(lean<.17,"Mounted shoulders stay within ten degrees of vertical across grades")
 # Seeded stances straddle ledges and exercise the limits of leg travel.
 var terrain=Slope.new()
 terrain.crowns=[{summit={p=Vector2.ZERO}}]
 terrain.show_fragments=true
 terrain.support_mesh=world.arcana.support_mesh
 var mount=rider.steed
 var shoes=shoe_vertices(mount)
 var heroes:Array[Vector2]=[Vector2(1.2,0.)]
 var clear=world.formation.mount_space(Vector2.ZERO,PI*.5,1.,heroes)
 check(clear.x<-.4 and clear.length()<=.441,"A facing horse leaves space for a nearby hero")
 check(world.formation.mount_space(Vector2.ZERO,-PI*.5,1.,heroes)==Vector2.ZERO,"A hero behind the mount does not push it backwards")
 var rest_yaw=world.formation.foot_heading(actor,.5,1)
 check(rest_yaw==world.formation.foot_heading(actor,.5,1) and rest_yaw!=world.formation.foot_heading(actor,.5,2),"Resting bearings vary and reproduce by identity")
 actor.action=.1
 check(world.formation.foot_heading(actor,.5,1)==.5,"An attack releases the idle bearing")
 actor.action=0.
 var original_lead=mount.lead
 mount.lead=1.
 var right=world.formation.resting_heading(actor,.5)
 mount.lead=-1.
 var left=world.formation.resting_heading(actor,.5)
 check(right>.5 and left<.5 and is_equal_approx(right+left,1.),"Idle horses angle either side of the formation bearing")
 var prior_position=actor.position
 for side in [-1.,1.]:
  actor.position=Vector3(5.*side,3.,0.)
  check(side*world.formation.resting_heading(actor,0.,terrain)<0.,"Resting mount turns into cross slope "+str(side))
 actor.action=1.
 check(world.formation.resting_heading(actor,.5,terrain)==.5,"An attack releases the slope turn")
 actor.action=0.
 actor.pace=.8
 check(world.formation.resting_heading(actor,.5,terrain)==.5,"Movement releases the slope turn")
 actor.position=prior_position
 check(world.formation.foot_heading(actor,.5,1)==.5,"Marching infantry follow the order bearing exactly")
 check(world.formation.resting_heading(actor,.5)==.5,"Moving horses follow the order bearing exactly")
 actor.pace=0.
 mount.lead=original_lead
 # The knee folds toward the head and the hock away without dragging the shoe.
 actor.rotation=Vector3.ZERO
 mount.lead=0.
 mount.trot(actor,null)
 for front in [true,false]:
  var foot=mount.hooves[0 if front else 1]
  var leg=mount.joints["frontLeg.L_03" if front else "rearHorselink.L"]
  var before=mount.rig.get_bone_global_pose(foot)
  var knee=mount.rig.get_bone_global_pose(leg).origin
  var lift=mount.rig.global_basis.inverse()*(Vector3.UP*.065)
  var leftover=mount.fit_leg(leg,foot,front,lift,1.)
  var after=mount.rig.get_bone_global_pose(foot)
  var displacement=mount.rig.global_basis*(mount.rig.get_bone_global_pose(leg).origin-knee)
  check(displacement.z*(1. if front else -1.)>.035,"Loaded joint flexes in its anatomical direction "+str(front))
  check((mount.rig.global_basis*leftover).length()<.014 and after.basis.is_equal_approx(before.basis),"Leg flexion preserves shoe angle and absorbs the lift "+str(front))
 # The outside front toe can catch a narrow raised edge between the tip and heel.
 for fixture in [[-.677361,6.786279,38*2.39996+6.82*.43,1.],
  [-3.44016,2.016188,2.2233784,.999535],[-5.104576,3.833853,5.186941,-.59621],[-4.877312,6.190829,5.895378,.508098]]:
  actor.position=Vector3(fixture[0],0.,fixture[1])
  actor.rotation=Vector3(0.,fixture[2],0.)
  mount.lead=fixture[3]
  world.formation.align_mount(actor,terrain)
  mount.trot(actor,null)
  mount.plant(actor,terrain)
  var worst=0.
  for shoe in shoes: worst=maxf(worst,absf(sole_gap(mount.rig,shoe,terrain)))
  check(worst<.05,"All four hooves reach the ledge at "+str(actor.position))
  var poses=[]
  for foot in mount.hooves: poses.append(mount.rig.get_bone_global_pose(foot))
  terrain.support_cache.clear()
  actor.breath_time+=.4
  mount.trot(actor,null)
  mount.plant(actor,terrain)
  var reused=terrain.support_cache.is_empty()
  for i in 4:
   reused=reused and poses[i].is_equal_approx(mount.rig.get_bone_global_pose(mount.hooves[i]))
  check(reused,"Head motion keeps the stationary footholds without new terrain queries")
  terrain.crowns[0].summit.p=Vector2(.7,.35)
  mount.trot(actor,null)
  mount.plant(actor,terrain)
  check(not terrain.support_cache.is_empty(),"Replacing the summit invalidates the resting pose")
  terrain.crowns[0].summit.p=Vector2.ZERO
 actor.pace=.7
 mount.trot(actor,null)
 terrain.support_cache.clear()
 mount.plant(actor,terrain)
 check(not terrain.support_cache.is_empty(),"A trotting horse samples the terrain again")
 actor.free()

func check_resting_mount(world,actor,mount):
 var saved=mount.lead
 var action=actor.action
 actor.action=0.
 var rig=mount.rig
 var neck=mount.joints.neck_01
 var foot=mount.hooves[0]
 var positions=[]
 var looks=[]
 var strides=[]
 for lead in [-1.,0.,1.]:
  mount.lead=lead
  mount.trot(actor,null)
  var neck_pose=rig.get_bone_pose_rotation(neck)
  looks.append(neck_pose)
  positions.append(rig.get_bone_global_pose(foot).origin)
  mount.trot(actor,null)
  check(neck_pose.is_equal_approx(rig.get_bone_pose_rotation(neck)),"Look direction is absolute on repeat sampling")
  check_summit_feet(world,actor,mount)
  actor.pace=1.
  mount.trot(actor,null)
  strides.append(rig.get_bone_global_pose(foot))
  actor.pace=0.
 check(looks[0].angle_to(looks[2])>.1,"Idle mounts look in different directions")
 check(positions[0].distance_to(positions[2])>.1,"Resting mounts stagger their forefeet")
 check(strides[0].is_equal_approx(strides[2]),"Resting stance yields to the moving stride")
 mount.lead=saved
 actor.action=action
 mount.trot(actor,null)

func check_summit_feet(world,actor,mount):
 var terrain=Slope.new()
 terrain.crowns=[{summit={p=Vector2.ZERO}}]
 terrain.show_fragments=true
 terrain.support_mesh=world.arcana.support_mesh
 var saved=actor.transform
 actor.transform=Transform3D.IDENTITY
 mount.trot(actor,null)
 var rig=mount.rig
 var rest=[]
 var centred=true
 for i in 4:
  var shoe=rig.global_transform*rig.get_bone_global_pose(mount.hooves[i])
  var centre=Vector3.ZERO
  for vertex in mount.SOLES[i]: centre+=shoe*(mount.sole_frames[i]*vertex)
  centre/=mount.SOLES[i].size()
  centred=centred and centre.distance_to(mount.sole_centre(rig.global_transform,i))<.001
 check(centred,"Hoof shadow origins follow the four animated sole outlines")
 for id in mount.hooves: rest.append((rig.global_transform*rig.get_bone_global_pose(id).origin).y)
 var shoes=shoe_vertices(mount)
 var spans=[]
 var gaps=[]
 var on_rock=0
 var worst=0.
 for j in 40:
  var ray=Vector2.from_angle(j*TAU/40.)
  for r in [3.,5.1,6.3,7.2,8.,9.4]:
   actor.position=Vector3(ray.x*r,0.,ray.y*r)
   actor.rotation=Vector3(0.,j*1.203,0.)
   world.formation.align_mount(actor,terrain)
   mount.trot(actor,null)
   mount.plant(actor,terrain)
   for i in 4:
    var point=rig.global_transform*rig.get_bone_global_pose(mount.hooves[i]).origin
    var p=Vector2(point.x,point.z)
    var floor_y=terrain.support(p)
    if floor_y-terrain.height(p)>.05: on_rock+=1
    worst=maxf(worst,absf(point.y-floor_y-rest[i]))
    var matrix=rig.global_transform*rig.get_bone_global_pose(mount.hooves[i])
    var edges=[]
    for vertex in mount.SOLES[i]:
     var pt=matrix*(mount.sole_frames[i]*vertex)
     edges.append(pt.y-terrain.support(Vector2(pt.x,pt.z)))
    if floor_y-terrain.height(p)<.004: spans.append(edges.max()-edges.min())
    gaps.append(sole_gap(rig,shoes[i],terrain))
 gaps.sort()
 var buried=gaps.filter(func(gap): return gap<-.05).size()
 spans.sort()
 # Use the perimeter spread to catch a hoof balanced on its toe.
 # Deep stone ledges are covered by the full sole penetration test.
 print("Hoof edge spread ",spans.size()," median ",spans[spans.size()/2]," p90 ",spans[int(spans.size()*.9)])
 check(spans.size()>480 and spans[spans.size()/2]<.011,"Median hoof edge spread on bare grades stays under 11 mm")
 print("Hoof sole range ",gaps.front()," to ",gaps.back(),", buried beyond 5 cm ",buried," / ",gaps.size())
 check(gaps.size()==960 and gaps.back()<.05,"No stationary shoe floats over 5 cm above the summit")
 check(buried==0 and gaps[480]>-.02,"All four hooves avoid deep penetration and the median sinks under 2 cm")
 check(on_rock>60 and worst<.05,"Stationary hooves stay within 5 cm of the stone and earth surface")
 actor.transform=saved
 mount.trot(actor,null)

func check_falls(game,actor):
 var world=game.world
 var sim=game.sim
 var mage=sim.u[2]
 var shooter=sim.u[1]
 var enemy=sim.u[5]
 var model=actor.champion_rig
 var standing=model.transform
 enemy.p=shooter.p+Vector2(0,-5)
 mage.p=shooter.p+Vector2.RIGHT*4.
 world.render(sim,1,.016)
 var victim=world.models[5]
 check(victim.visible,"Opponent is visible before the fall")
 sim.hurt(shooter,enemy,enemy.cap*10.)
 sim.hurt(enemy,mage,mage.cap*10.)
 world.render(sim,1,.016)
 check(world.departures.size()==1 and victim.collapse!=null,"Visible enemy death retains the interrupted pose")
 check(victim.champion_rig.mesh.material_overlay==world.flash,"Visible unmounted falls keep the contact flash")
 check(actor.collapse!=null and actor.visible,"Fallen ally stays in the rescue system")
 sim.clock+=.42
 mage.respawn-=.42
 world.render(sim,1,.016)
 check(victim.champion_rig.mesh.material_overlay==null,"The flash clears before the unmounted landing")
 check(model.rotation.x<-.25 and model.rotation.x>-1.5,"Body rotates through an intermediate pose")
 sim.clock+=1.5
 mage.respawn-=1.5
 world.render(sim,1,.016)
 check(world.departures.is_empty() and victim.is_queued_for_deletion(),"Enemy visuals retire within the budget")
 var hips=model.transform*model.rig.get_bone_pose_position(model.bones.Hips)
 check(hips.y>.1 and hips.y<.35 and model.rotation.x<-1.4,"Settled body rests on the ground")
 mage.carrier=1
 world.render(sim,1,.016)
 check(not actor.visible,"First-person carrier has no obstructing body")
 check(not model.equipment[0].visible,"Discarded items do not float around a carrier")
 sim.Rescue.revive(sim,mage)
 world.render(sim,1,.016)
 check(actor.collapse==null and model.transform.is_equal_approx(standing) and model.equipment[0].visible,"Revival restores the standing rig and equipment")
 var hero=sim.u[4]
 hero.hp=hero.cap
 hero.p=shooter.p+Vector2(0,-6.)
 world.render(sim,1,.016)
 world.impacts.reactions.clear()
 hero.p=Vector2(500.,390.)
 world.render(sim,1,.016)
 check(world.impacts.reactions.is_empty(),"Losing sight creates no contact effects")
 check(world.departures.is_empty(),"Losing sight of an enemy does not announce a death")

func check_ground_contact(actor,mage,fx):
 var terrain=Slope.new()
 var center=Vector2(actor.position.x,actor.position.z)
 terrain.crowns=[{summit={p=center-Vector2(2.,2.)}}]
 actor.update_shadow(mage,terrain)
 var grade=actor.ground_shadow.get_shader_parameter("grade")
 var forward=Vector2(0.,.32).rotated(-actor.rotation.y)
 var rise=terrain.height(center+forward)-terrain.height(center-forward)
 check(is_equal_approx(grade.y,rise/.64),"Contact plane follows the local forward slope")
 actor.update_shadow(mage)
 check(actor.ground_shadow.get_shader_parameter("grade")==Vector2.ZERO,"Hero clears the slope after leaving a summit")
 var victim={hp=actor.previous_hp,cap=mage.cap}
 fx.reaction(actor,victim,false,3)
 victim.hp*=.7
 fx.reaction(actor,victim,false,0)
 check(fx.reactions.is_empty(),"Undamaged units and minimal graphics skip hit particles")
 fx.reaction(actor,victim,false,2)
 check(fx.reactions.size()==1 and fx.reactions[0].style==2,"Heavy foot contact uses the lower of the two contact heights")
 var cards=fx.sparks.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2]
 check(cards.size()==14*6 and cards[-1].x==13.,"Both glint layers share the existing dust and spark draw")
 for i in 22: fx.reaction(actor,victim,true,2)
 check(fx.reactions.size()==12 and fx.reactions.back().style==3,"Heavy mounted hits share the bounded reaction batch")
 var push=Vector2(-actor.impact_side,-actor.impact_depth).rotated(-actor.rotation.y)
 check(fx.reactions.back().pose.basis.z.is_equal_approx(Vector3(push.x,0.,push.y)),"Impact particles align with world recoil")
 fx.animate(fx.reactions,fx.sparks,6,.08)
 check(fx.sparks.visible_instance_count==6,"Dropping detail trims visible reactions")
 fx.animate(fx.reactions,fx.sparks,6,.51)
 check(fx.sparks.visible_instance_count==0,"Hit particle batch retires in under a second")

func check_clash(game,offset=0):
 game.reset()
 game.pick=1
 game.start("solo",false)
 var sim=game.sim
 var center=Vector2(35.,-1.25)
 var dt=1./60.
 game.focus=center
 game.zoom=21.
 for i in [1,2,3]:
  sim.u[i].p=center+[Vector2.ZERO,Vector2(0.,4.6),Vector2(-1.8,2.45),Vector2(-5.,3.)][i]
  sim.u[i].goal=sim.u[i].p
 # Exercise different resting shield heights across the runs.
 for i in offset: sim.spawn("soldier",0,Vector2(-54.,i))
 var a=sim.spawn("soldier",0,center-Vector2(1.53,0.))
 var b=sim.spawn("soldier",1,center+Vector2(1.53,0.))
 a.face=PI*.5
 b.face=-PI*.5
 var hp=b.hp
 var fx=game.world.impacts
 for tick in range(-26,132):
  var frame=tick if tick<57 else tick-83
  if tick>=-12 and tick<0:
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
  if frame==2:
   check(b.hp<hp and defender.contact_pending() and defender.recovery_step==0.,"Melee damage precedes the physical response")
   check(fx.trails.is_empty() and fx.reactions.size()==1 and fx.reactions[0].time<0.,"No projectile or early sparks during windup")
  if frame==5:
   var sword=game.world.models[a.id].champion_rig.equipment[0]
   var shield=defender.champion_rig.equipment[1]
   var tip=sword.global_transform*(Vector3.UP*sword.mesh.get_aabb().end.y)
   var target=shield.global_transform*shield.mesh.get_aabb().get_center()
   var hit_mark=fx.reactions[0]
   var rgb=hit_mark.tint
   var boss=hit_mark.pose.origin+(Vector3(rgb.r,rgb.g,rgb.b)-Vector3.ONE*.5)*6.
   check(rgb.a==0. and boss.distance_to(target)<.001 and not hit_mark.has("defender"),"Spark releases from the animated shield boss")
   check(tip.distance_to(target)<.15,"Sword reaches the shield on contact")
   check(shield.mesh.get_aabb().has_point(shield.to_local(tip)),"Blade tip stays in the shield bounds on approach and in guard")
   check(not defender.contact_pending() and fx.reactions.size()==1 and fx.reactions[0].time>=0.,"Sparks appear on contact")
  if frame==11: check(defender.recovery_step>0.,"Defender yields after contact")
  if frame==48: check(defender.recovery_step==0. and fx.reactions.is_empty(),"Duel recovers cleanly")
 var archer=sim.spawn("archer",0,a.p)
 sim.basic_attack(archer,b,sim.troop_stats(archer),false)
 game.world.render(sim,game.me,dt)
 check(not game.world.models[b.id].melee_hit and not fx.trails.is_empty(),"Close arrows retain their projectile and immediate reaction")

# Unit origins omit the forward hooves and the offsets used to clear
# neighbouring riders. Allow for toes and heels beyond the joint
# positions, both during the transition and once the lens settles.
func check_rank_framing(game):
 game.reset()
 game.pick=0
 game.start("solo",false)
 var sim=game.sim
 var site=Vector2(33.,-2.)
 sim.u[game.me].p=site
 sim.u[game.me].goal=site
 game.focus=site
 var troops=[]
 for i in 16:
  var at=site+Vector2((1. if i%2 else -1.)*(1.2+2.*(i/8)),(i/2%4-2)*1.87)
  troops.append(sim.spawn("cavalry" if i<8 else "soldier",i%2,at))
 var cam=game.world.cam
 var height=cam.get_viewport().get_visible_rect().size.y
 for offset in [Vector2(1.,-4.),Vector2(-3.,1.5),Vector2.ZERO,Vector2(0.,-7.)]:
  sim.crowns[0].summit={p=site+offset,ends=30.}
  for frame in 50:
   game.camera(.016)
   game.world.render(sim,game.me,.016)
   if frame in [11,49]:
    check(rank_fits(game.world,troops,cam,height),"Ridge camera frames helmets, boots and hooves "+str(offset)+" frame "+str(frame+1))

func rank_fits(world,troops,cam,height):
 var fits=true
 var bottom=height*.98
 for troop in troops:
  var model=world.models[troop.id].champion_rig
  var rig=model.rig
  var head=rig.global_transform*rig.get_bone_global_pose(model.bones.Head).origin
  fits=fits and cam.unproject_position(head+Vector3.UP*.22).y>0.
  if model.steed:
   for i in 4:
    var sole=model.steed.sole_centre(model.steed.rig.global_transform,i)
    fits=fits and cam.unproject_position(sole).y<bottom
  else:
   for id in ["LeftFoot","RightFoot"]:
    var foot=rig.global_transform*rig.get_bone_global_pose(model.bones[id]).origin
    fits=fits and cam.unproject_position(foot-Vector3.UP*.08).y<bottom
 return fits
