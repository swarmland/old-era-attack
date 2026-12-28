extends SceneTree
var failures=0

func check(ok,what):
 if ok: print("PASS ",what)
 else:
  failures+=1
  push_error(what)

func _initialize(): run.call_deferred()

func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.pick=3
 g.start("solo",false)
 var world=g.world
 var m=g.sim
 for model in ["palace0","curtain2","bridge2","wall0","hoard2","farm0"]:
  var arrays=world.kit[model].surface_get_arrays(0)
  var weights=arrays[Mesh.ARRAY_TEX_UV2]
  var valid_shade=weights!=null and weights.size()==arrays[Mesh.ARRAY_VERTEX].size()
  var shaded=false
  if valid_shade:
   for uv in weights:
    if uv.x>.1: shaded=true
    if uv.y!=0. or uv.x<0. or uv.x>1.: valid_shade=false
  check(valid_shade and shaded,"Baked shading without wind on "+model)
 var ears=world.kit.wheat0.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2]
 check(ears!=null and ears[0]==Vector2(0,1),"Crop uses wind without static occlusion")
 var icons=g.hud.icons
 var sheet=icons.sheet
 var valid=sheet!=null and sheet.get_size()==Vector2(512,512)
 for key in icons.strokes:
  valid=valid and icons.regions.has(key) and Rect2(Vector2.ZERO,sheet.get_size()).encloses(icons.regions[key])
 check(valid,"Every command glyph fits the shared atlas")
 check(world.ground_cover.size()>1 and world.ground_cover.size()<=60,"Ground cover uses bounded patches")
 var localized=true
 for patch in world.ground_cover:
  var extent=patch.mesh.get_aabb().size
  if extent.x>26. or extent.z>26. or patch.cast_shadow!=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF: localized=false
 check(localized,"Individual meadow cells can be culled without shadow work")
 var banks=get_nodes_in_group("riverbank")
 var bounded=banks.size()==4
 for bank in banks:
  bounded=bounded and bank.mesh.get_aabb().size.z<27. and bank.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 check(bounded,"Reeds and lilies are culled in short river sections without shadow draws")
 check(world.low_meadow.get_shader_parameter("noise_map")==world.daylight.mesh.material.get_shader_parameter("clouds"),"Both skies share the meadow cloud field")
 var dense=0
 var coarse=0
 for patch in world.ranges: dense+=patch.mesh.get_faces().size()
 for patch in world.low_ranges: coarse+=patch.mesh.get_faces().size()
 check(world.low_ranges.size()==world.ranges.size() and coarse>0 and coarse*5<dense,"Potato skyline keeps coverage under a fifth of the triangle count")
 var p=Vector2.ZERO
 var ally=m.spawn("soldier",0,p)
 var foe=m.spawn("archer",1,p+Vector2.RIGHT)
 g.zoom=45
 g.focus=p
 g.camera(.016)
 m.windup(m.u[6],p,4.,55.,1.)
 var state=hash([m.u,m.banks,m.strikes,m.clock])
 for level in [3,0,1,2,3]:
  g.set_graphics(level)
  for i in 128:
   m.fx(p,p,Color.ORANGE,4.)
   m.fx(p-Vector2.RIGHT*6,p,Color.CYAN)
  world.render(m,g.me,.016)
  var fx=world.impacts
  check(fx.cloud.visible_instance_count==fx.BURSTS[level] and fx.lines.visible_instance_count==fx.TRAILS[level],"Bounded storm on "+g.GRAPHICS[level])
  check(banks.all(func(node): return node.is_visible_in_tree()==(level!=0)),"River foliage skips Potato")
  var skyline=world.low_ranges if level==0 else world.ranges
  var hidden=world.ranges if level==0 else world.low_ranges
  check(skyline.all(func(node): return node.visible) and hidden.all(func(node): return not node.visible),"Only the selected skyline renders")
  check(world.veil.material_override.get_shader_parameter("visibility_map")==world.fog_texture,"Fog uses the live visibility mask")
  check(world.fields[0].visible and world.veil.visible,"Telegraph and fog remain active")
  check(world.models[ally.id].get_meta("instanced",false) and world.models[foe.id].get_meta("instanced",false),"Army batches both visible factions")
  if level==0:
   var batch=world.formation.groups["soldier"+str(2*m.crowns[0].race)].multimesh
   check(batch.use_colors and batch.visible_instance_count>0,"Active soldier batches carry per-instance colours")
  check(world.meadow.get_shader_parameter("turf_diff").get_width()==(256 if level==0 else 1024),"Surface resolution matches tier")
  check(world.water_sites.size()==8 and world.daylight.mesh.material.get_shader_parameter("terrain_rays")== (level==3),"Eight springs and tier-specific ray settings")
  check(hash([m.u,m.banks,m.strikes,m.clock])==state,"Graphics leave simulation unchanged")
  world.render(m,g.me,1.)
  check(fx.cloud.visible_instance_count==0 and fx.lines.visible_instance_count==0,"Burst slots expire")
 check(world.ground_cover.all(func(node): return not node.visible),"Wide strategy view skips tiny grass")
 check(icons.sheet==sheet,"Preset changes reuse the symbol atlas")
 for i in 25: world.adapt(.035)
 check(world.reduced and world.detail==1 and g.graphics==3,"Sustained slow frames shed detail")
 for i in 60: world.adapt(.016)
 check(world.reduced,"Brief recovery does not cause flicker")
 for i in 210: world.adapt(.016)
 check(not world.reduced and world.detail==3,"Sustained recovery restores the requested tier")
 foe.p=Vector2(67,40)
 world.render(m,g.me,.016)
 check(not world.models[foe.id].visible and not world.models[foe.id].get_meta("instanced",false),"Fog removes stale batches")
 g.zoom=21
 g.camera(.016)
 world.render(m,g.me,.016)
 check(world.models[ally.id].visible and not world.models[ally.id].get_meta("instanced",false),"Zoom restores articulated troops")
 check(world.ground_cover.all(func(node): return node.visible and node.visibility_range_end==0.),"Close overhead view uses frustum alone")
 world.cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 world.render(m,g.me,.016)
 var tree=m.spawn("tree",2,Vector2(-3.,4.))
 world.cam.position=world.pos(tree.p)+Vector3(2.,1.,4.)
 world.render(m,g.me,.016)
 var woodland=world.models[tree.id].get_node("Woodland")
 check(world.litter.size()==2 and woodland.mesh in world.litter,"Forest floor shares seasonal meshes")
 check(woodland.visible and woodland.visibility_range_end<=25.,"Tree detail limited to nearby perspectives")
 for tier in [0,1,2,3]:
  g.set_graphics(tier)
  world.render(m,g.me,.016)
  check(woodland.visible==(tier>=2),"Understorey follows "+g.GRAPHICS[tier])
 world.cam.projection=Camera3D.PROJECTION_ORTHOGONAL
 world.render(m,g.me,.016)
 check(not woodland.visible,"Overhead camera skips understorey")
 world.cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 world.render(m,g.me,.016)
 var far=world.ground_cover[0].visibility_range_end
 check(far>world.blade_material.get_shader_parameter("fade_end"),"Ground camera fades blades before patch removal")
 for i in 25: world.adapt(.035)
 check(world.ground_cover[0].visibility_range_end<far,"Adaptive detail reduces grass distance")
 for i in 260: world.adapt(.016)
 check(world.ground_cover[0].visibility_range_end==far,"Grass returns after stable frame times")
 m.clock=m.Dragon.WAKE
 m.u[1].p=m.Dragon.DEN+Vector2.DOWN*5.
 m.Dragon.update(m)
 m.Dragon.provoke(m)
 var boss=m.u[m.raid.id]
 boss.wait=.72
 world.render(m,g.me,.016)
 var rig=world.models[boss.id]
 var brood=world.models[m.raid.brood[0]]
 check(rig.visible and rig.wings.size()==2 and rig.jaw.get_parent()==rig.skull,"Dragon joints follow the skull and shoulders")
 check(rig.skin.get_shader_parameter("scutes")!=null and rig.skin!=brood.skin,"Dragon hide loaded and brood materials independent")
 check(rig.skin.get_shader_parameter("breath")>.9 and brood.skin.get_shader_parameter("breath")==0.,"Only the boss charges breath")
 var mouth=world.dragon_mouth
 boss.wait=0.
 world.render(m,g.me,.016)
 check(mouth.is_finite() and mouth.distance_to(world.pos(boss.p))<7. and mouth.distance_to(world.dragon_mouth)>.1,"Fire origin follows the posed head")
 g.queue_free()
 await process_frame
 quit(failures)
