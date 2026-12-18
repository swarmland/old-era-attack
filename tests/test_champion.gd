extends SceneTree
var failed=false

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  push_error(label)
  failed=true

func _initialize(): run.call_deferred()

func shading(target,key):
 for i in target.mesh.get_surface_count():
  var colors=target.mesh.surface_get_arrays(i)[Mesh.ARRAY_COLOR]
  var dark=false
  var bright=false
  if colors:
   for color in colors:
    if color.r<.8: dark=true
    if color.r>.93: bright=true
    if dark and bright: break
  check(dark and bright,key+" has baked visibility on surface "+str(i))

func check_portrait(model):
 var Profiles=preload("res://render/cast_profiles.gd")
 var key=model.style
 var mat=model.mesh.get_active_material(0)
 var hero=Profiles.LIVERY.has(key)
 check(bool(mat.get_shader_parameter("hero"))==hero,key+" uses the correct finish")
 if not hero: return
 check(mat.get_shader_parameter("cloth")==Color(Profiles.LIVERY[key][1]),key+" signature dye")
 var exposed=key!="vanguard"
 check(mat.get_shader_parameter("portrait")==exposed,key+" face visibility")
 if not exposed: return
 var arrays=model.mesh.mesh.surface_get_arrays(0)
 var coords=arrays[Mesh.ARRAY_TEX_UV2]
 var colors=arrays[Mesh.ARRAY_COLOR]
 var eyes=0
 if coords:
  for i in coords.size():
   var uv=coords[i]
   if colors[i].b>.8 and colors[i].g>.8 and Vector2(abs(uv.x)-1.,uv.y).length()<.35:
    eyes|=1 if uv.x<0 else 2
    if eyes==3: break
 check(eyes==3,key+" both eyes align to the skinned face")

# A full-transform IK write slowly stretches the forearms. Check the
# invariant early, before the bad skin triangles become visible at distance.
func sustained_reach(actor,key):
 var model=actor.champion_rig
 var rig=model.rig
 var unit={k=key.left(-1),hit=0.,wait=0.,weapon=0}
 var joints=[]
 for part in ["RightArm","LeftArm","RightForeArm","LeftForeArm","RightUpLeg","LeftUpLeg","RightLeg","LeftLeg","RightFoot","LeftFoot"]:
  var id=model.bones[part]
  joints.append([id,rig.get_bone_pose_position(id),rig.get_bone_pose_scale(id)])
 var count=180000 if "endurance" in OS.get_cmdline_user_args() else 3072
 for tick in count:
  unit.wait=.4 if tick%71==0 else 0.
  unit.weapon=(tick/100)%9
  actor.pose(unit,Vector3(.06,0,.025),.016,null)
  if unit.k=="warrior" and tick%600<300:
   model.reach("Right",Vector3(-1.4,1.04,0))
   model.reach("Left",Vector3(1.4,1.04,0))
  if tick%256!=255 and tick!=count-1: continue
  for joint in joints:
   var id=joint[0]
   var pose=rig.get_bone_global_pose(id)
   if not pose.is_finite() or not rig.get_bone_pose_position(id).is_equal_approx(joint[1]) or not rig.get_bone_pose_scale(id).is_equal_approx(joint[2]):
    check(false,"%s %s drifted after %d poses"%[key,rig.get_bone_name(id),tick+1])
    return
 check(true,"%s keeps limb lengths and scale over %d poses"%[key,count])
 # Make sure the solver still reaches a target within the arm span.
 var target=rig.get_bone_global_pose(model.bones.RightArm).origin+Vector3(.04,-.21,.23)
 model.reach("Right",target)
 check(rig.get_bone_global_pose(model.bones.RightHand).origin.distance_to(target)<.001,key+" reaches the requested wrist position")

func run():
 var world=preload("res://render/world.gd").new()
 root.add_child(world)
 check_loaded_diagonals(world)
 check_mount_size(world)
 var finishes={}
 var uniforms={}
 var reused=true
 for id in 15:
  var rider=world.Gait.new()
  world.add_child(rider)
  rider.assemble(world,"cavalry0",id)
  var finish=rider.champion_rig.steed.body.get_active_material(0)
  var coat=finish.get_shader_parameter("coat")
  if finishes.has(coat): check(finish==finishes[coat],"Repeated coats share their material")
  finishes[coat]=finish
  var fabric=rider.champion_rig.mesh.get_active_material(0)
  var dye=fabric.get_shader_parameter("livery")
  if uniforms.has(dye): reused=reused and uniforms[dye]==fabric
  uniforms[dye]=fabric
  rider.free()
 check(uniforms.size()==4 and reused,"Riders share a bounded set of four tunic and armour finishes")
 check(finishes.size()==5,"Mounted units vary within the same team")
 var actors=[]
 for team in 2:
  var actor=world.Gait.new()
  world.add_child(actor)
  actor.assemble(world,"warrior"+str(team),team)
  actors.append(actor)
  var model=actor.champion_rig
  check(model!=null,"Vanguard loads the rig on team "+str(team))
  if not model: continue
  check(model.rig.get_bone_count()==28 and model.mesh.skin!=null,"Skinned Vanguard")
  var mat=model.mesh.material_override
  check(mat.get_shader_parameter("ember")==bool(team),"Correct faction dye")
  for slot in ["dye","tooling","finish"]:
   var tex=mat.get_shader_parameter(slot)
   check(tex.get_width()>=2048,"PBR map "+slot)
   check(tex.get_image().has_mipmaps(),"Distance filtering for "+slot)
  var unit={k="warrior",hit=0.,wait=0.,cd=[0.,0.,0.,0.]}
  var knee=model.bones.LeftLeg
  var initial=model.rig.get_bone_pose_rotation(knee)
  var bent=false
  var step=false
  for frame in 60:
   if actor.pose(unit,Vector3.BACK*.06,1./60.,null): step=true
   if model.rig.get_bone_pose_rotation(knee).angle_to(initial)>.35: bent=true
  check(step and bent,"Locomotion bends the rig and triggers footfalls")
  var grip=model.equipment[0].position
  unit.wait=.8
  for frame in 8: actor.pose(unit,Vector3.ZERO,.016,null)
  check(model.equipment[0].position.distance_to(grip)>.2,"Swing moves the hand prop")
 if not failed:
  check(actors[0].body.mesh==actors[1].body.mesh,"Both banners share the heavy mesh")
  check(actors[0].champion_rig.rig!=actors[1].champion_rig.rig,"Separate skeletons")
 var maps=world.character_maps
 var textures=actors[0].body.material_override
 var color_map=textures.get_shader_parameter("dye")
 var original=color_map.get_width()
 for low in [true,false]:
  maps.quality(low)
  var deadline=Time.get_ticks_msec()+15000
  while (maps.task>=0 or maps.pending) and Time.get_ticks_msec()<deadline:
   maps.pump()
   await process_frame
  check(color_map==textures.get_shader_parameter("dye"),"Tier change keeps the shared binding")
  check(color_map.get_width()==(maps.SMALL if low else original),"Texture size restored from original source")
 for group in preload("res://tools/render_cast.gd").GROUPS.values():
  for key in group:
   var actor=world.Gait.new()
   world.add_child(actor)
   actor.assemble(world,key,3)
   var model=actor.champion_rig
   check(model!=null and model.mesh.skin!=null,key+" boots with a skinned model")
   if not model: continue
   shading(model.mesh,key)
   check_portrait(model)
   if model.steed:
    shading(model.steed.body,"horse")
    var front=model.steed.landing(true,PI*.5)
    var back=model.steed.landing(false,PI*.5)
    var next=model.steed.landing(true,PI*1.5)
    check(absf(front.z-back.z)>.72 and front.x*back.x<0.,key+" diagonal hoof pair")
    check(next.x*front.x<0.,key+" alternates the landing side")
   if model.style in model.HOUSEHOLD:
    check(model.mesh.mesh.get_surface_count()==2 and model.equipment.size()==2,key+" fitted armor and shield")
    var helmet=model.mesh.get_surface_override_material(1)
    check(helmet.get_shader_parameter("ember")==key.ends_with("1"),key+" headpiece carries the same faction")
   if key=="warrior0":
    var slope=preload("res://render/arcana_art.gd").new()
    slope.crowns=[{summit={p=Vector2.ZERO}}]
    actor.position=Vector3(5.,slope.height(Vector2(5.,0.)),0.)
    var stance={k="warrior",hit=0.,wait=0.}
    actor.pose(stance,Vector3.ZERO,.016,null)
    var hip=model.rig.get_bone_pose_position(model.bones.Hips)
    var starts=[]
    for foot in [model.bones.LeftFoot,model.bones.RightFoot]:
     starts.append(model.rig.global_transform*model.rig.get_bone_global_pose(foot).origin)
    model.follow_ground(actor,slope)
    var i=0
    for foot in [model.bones.LeftFoot,model.bones.RightFoot]:
     var end=model.rig.global_transform*model.rig.get_bone_global_pose(foot).origin
     var gap=slope.height(Vector2(end.x,end.z))-actor.position.y
     check(absf(gap)>.01 and absf(end.y-starts[i].y-gap)<.035,"Uphill stance follows each ankle "+str(i))
     i+=1
    actor.pose(stance,Vector3.ZERO,.016,null)
    check(model.rig.get_bone_pose_position(model.bones.Hips).distance_to(hip)<.006,"Leaving a slope clears pelvis compensation")
    actor.position=Vector3.ZERO
   if key=="warrior0": check(model.mesh.material_override==actors[0].body.material_override,"Same team shares the finish")
   var unit={k=key.left(-1),hit=.1,wait=0.}
   var before=model.rig.get_bone_global_pose(model.bones.RightHand)
   for frame in 24:
    if frame==7: unit.wait=.8
    actor.pose(unit,Vector3.BACK*.05,.016,null)
   var after=model.rig.get_bone_global_pose(model.bones.RightHand)
   check(after.is_finite() and after.origin.distance_to(before.origin)>.01,key+" animates under load")
   if key in ["wizard0","tidecaller2"]:
    var staff=model.equipment[0]
    check(staff.mesh==world.view_model.relics.model("tide-staff") and staff.mesh!=null,key+" carries the shared Tide Staff")
   if key.begins_with("shooter"):
    var prop=model.equipment[0]
    var lineage=int(key.right(1))/2
    check(prop.material_override.get_shader_parameter("lineage")==lineage,"Lineage finish on "+key)
    for slot in world.view_model.carried.size():
     unit.weapon=slot
     actor.pose(unit,Vector3.ZERO,.016,null)
     var textured=prop.material_override.shader==preload("res://render/shaders/relic.gdshader")
     check(textured==(slot in [0,2]) and prop.material_override.get_shader_parameter("lineage")==lineage,key+" material follows slot "+str(slot))
     check(prop.mesh==world.view_model.carried[slot] and prop.transform.is_finite(),key+" carries slot "+str(slot))
   if key in ["shooter0","shooter2","shooter4","warrior0"]: sustained_reach(actor,key)
   if key=="archon0":
    unit.k="wizard"
    unit.spell={pulses=0,slot=2}
    actor.pose(unit,Vector3.ZERO,.016,null)
    for frame in 18: actor.pose(unit,Vector3.ZERO,.016,null)
    var halfway=model.rig.get_bone_pose_position(model.bones.Hips).y
    check(halfway>.45 and halfway<1.1,"Meditation passes through a bent-knee pose")
    for frame in 24: actor.pose(unit,Vector3.ZERO,.016,null)
    check(model.rig.get_bone_pose_position(model.bones.Hips).y<.4 and not model.equipment[0].visible,"Meditation sits the elf and hides the staff")
    unit.spell={}
    for frame in 32: actor.pose(unit,Vector3.ZERO,.016,null)
    check(model.rig.get_bone_pose_position(model.bones.Hips).y>.8 and model.equipment[0].visible,"Ending meditation restores the stance and staff")
   if key in ["treant2","golem2","shooter0","warrior0"]:
    var size=model.scale
    var stable=true
    for frame in 32:
     actor.fall(3,frame/30.)
     stable=stable and model.transform.is_finite() and model.scale.is_equal_approx(size)
    check(stable,key+" retains authored proportions throughout a fall")
    actor.pose(unit,Vector3.ZERO,.016,null)
    check(model.scale.is_equal_approx(size),key+" recovers at the original scale")
   actor.queue_free()
 world.queue_free()
 await process_frame
 quit(1 if failed else 0)

func check_loaded_diagonals(world):
 var actor=world.Gait.new()
 world.add_child(actor)
 actor.assemble(world,"cavalry0",14)
 var mount=actor.champion_rig.steed
 var furthest=0.
 var highest=0.
 var cues=0
 var gap=0.
 actor.pace=.832
 actor.phase=0.
 for j in 96:
  var step=actor.TROT_LENGTH/96.
  var beat=actor.advance_stride(step,step/3.2)
  actor.position.z+=step*actor.scale.z
  mount.trot(actor,null)
  if beat:
   cues+=1
   for front in [false,true]:
    gap=maxf(gap,absf(mount.landing(front,actor.phase).y))
  for i in 4:
   var stance=PI if i==1 or i==2 else 0.
   var angle=wrapf(actor.phase-stance,-PI,PI)
   if absf(angle)>.75: continue
   var point=mount.sole_centre(mount.rig.global_transform,i)
   # Derive the fixed world contact from the beat number. Measuring
   # against the moving actor would hide any accumulated foot slide.
   var beat_index=roundi(((j+1)*TAU/96.-stance)/TAU)
   var anchor=(mount.rest_shoes[i].z+actor.TROT_LENGTH*(beat_index+stance/TAU))*actor.scale.z
   furthest=maxf(furthest,absf(point.z-anchor))
   highest=maxf(highest,absf(point.y))
 print("Loaded diagonal drift ",furthest," height ",highest," cue gap ",gap)
 check(furthest<.01 and highest<.015,"Loaded diagonal pairs stay planted through midstance")
 check(cues==2 and gap<.03,"Both trot beats sound within 3 cm of touchdown")
 actor.turn=.25
 actor.phase=0.
 mount.trot(actor,null)
 var contact=mount.sole_centre(mount.rig.global_transform,0)
 actor.rotation.y=.08
 actor.phase=.11
 actor.position.z+=actor.TROT_LENGTH*.11/TAU*actor.scale.z
 mount.trot(actor,null)
 var planted=mount.sole_centre(mount.rig.global_transform,0)
 check(contact.distance_to(planted)<.01,"A loaded front hoof holds its position as the saddle turns")
 actor.phase=2.4
 mount.trot(actor,null)
 check((mount.planted_mask&1)==0,"The swing releases the outside hoof")
 actor.turn=0.
 mount.trot(actor,null)
 check(mount.planted_mask==0,"Returning to a straight trot releases all turn anchors")
 actor.free()

func check_mount_size(world):
 for key in ["cavalry0","scout1"]:
  var actor=world.Gait.new()
  world.add_child(actor)
  actor.assemble(world,key,14)
  var rider=actor.champion_rig
  var mount=rider.steed
  var height=mount.body.mesh.get_aabb().size.y*mount.body.global_basis.y.length()
  check(height>2.30 and height<2.45,key+" horse stands taller than the 2.08 unit infantry rig")
  check(is_equal_approx(rider.global_basis.y.length(),.96),key+" rider retains human proportions")
  var local=actor.global_transform.affine_inverse()*rider.global_transform
  var hip=local*rider.rig.get_bone_global_pose(rider.bones.Hips).origin
  var surface=-INF
  var triangles=mount.body.mesh.get_faces()
  for i in range(0,triangles.size(),3):
   var hit=Geometry3D.ray_intersects_triangle(hip+Vector3.UP,Vector3.DOWN,triangles[i],triangles[i+1],triangles[i+2])
   if hit!=null: surface=maxf(surface,hit.y)
  # The imported pelvis joint is the seat pivot. Compare to the
  # surface under that pivot, excluding the raised pommel and cantle.
  check(absf(hip.y-surface)<.03,key+" pelvis stays in the saddle")
  var path="res://art/champions/"+key.left(-1)+".lod"
  var data=FileAccess.open(path,FileAccess.READ).get_var()
  var bounds=AABB()
  for point in data[0]: bounds=bounds.expand(point)
  var head=local*rider.rig.get_bone_global_pose(rider.bones.Head).origin
  print(key," helmet clearance ",bounds.end.y-head.y," hip ",hip.y)
  check(bounds.end.y>head.y and bounds.end.y<head.y+.4,key+" reduced mesh includes the mounted rider at helmet height")
  actor.free()
