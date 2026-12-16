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
 for key in ["water","meadow","low_ground","daylight","enamel"]:
  var shader=load("res://"+key+".gdshader")
  check(not shader.get_shader_uniform_list().is_empty(),key+" shader compiles with its includes")
 var m=g.sim
 world.fog.fill(Color.WHITE)
 world.reveal_disk(Vector2i(1,1),4)
 world.reveal_disk(Vector2i(7,1),4)
 check(world.fog.get_pixel(0,0).a==0 and world.fog.get_pixel(1,5).a==0,"Fog stamp clips at map edge and includes radius")
 check(world.fog.get_pixel(3,3).a==0 and world.fog.get_pixel(4,4).a==1,"Overlapping vision leaves no square corners or seams")
 shooter_art(world.view_model,m.u[1].duplicate(true))
 var camp_models={}
 for key in m.Guardians.MODELS:
  var mesh=world.kit.get(key)
  check(mesh!=null and not camp_models.has(mesh),"Distinct camp model "+key)
  camp_models[mesh]=true
 for key in ["sun_knight0","stonewarden0","reaver0","king0","shooter2","wizard0","tidecaller2"]:
  var arrays=world.kit[key+"8"].surface_get_arrays(0)
  var skin=0
  for color in arrays[Mesh.ARRAY_COLOR]:
   if color.a>.955 and color.a<.985:
    skin+=1
    if (color.a<.966)!=(key not in ["wizard0","tidecaller2"]):
     skin=-1
     break
  check(skin>0,"Correct face atlas on "+key)
 for role in ["king","shooter"]:
  var shapes=[]
  for race in 3:
   var key=role+str(2*race)
   var vertices=world.kit[key+"8"].surface_get_array_len(0)
   shapes.append(vertices)
   check(vertices==world.kit[role+str(2*race+1)+"8"].surface_get_array_len(0),"Both banners share "+key+" geometry")
  check(shapes[0]!=shapes[1] and shapes[0]!=shapes[2] and shapes[1]!=shapes[2],role+" has three distinct silhouettes")
 for model in ["palace0","curtain2","bridge2","wall0","hoard2","farm0",
    "warrior0","king2","shooter4","geomancer1","archer0","villager1","scout1","guard2","warden2","tidecaller2"]:
  var arrays=world.kit[model].surface_get_arrays(0)
  var weights=arrays[Mesh.ARRAY_TEX_UV2]
  var valid_shade=weights!=null and weights.size()==arrays[Mesh.ARRAY_VERTEX].size()
  var shaded=false
  var hero=model in ["warrior0","king2","shooter4","geomancer1"]
  var dressed=false
  var costume=hero or model in ["archer0","villager1","scout1","guard2","warden2","tidecaller2"]
  if valid_shade:
   for uv in weights:
    if uv.x>.1: shaded=true
    if uv.x<0. or uv.x>1.: valid_shade=false
    if uv.y!=0.:
     if costume and (uv.y in [-1.,-2.,-3.,-4.] or (uv.y<=-10. and uv.y>=-25.)): dressed=true
     elif model in ["archer0","villager1","scout1"] and uv.y==-5.: continue
     else: valid_shade=false
  if costume: check(dressed,"Wardrobe mapped on "+model)
  check(valid_shade and shaded,"Baked shading without wind on "+model)
 var roof_colors={}
 for kind in ["armory","stable","academy","palace"]:
  var mesh=world.kit[kind+"0"]
  var geometry=mesh.surface_get_arrays(0)
  var cloth=0
  var pins=0
  var panes=0
  var roof={}
  for i in geometry[Mesh.ARRAY_VERTEX].size():
   var uv=geometry[Mesh.ARRAY_TEX_UV][i]
   if uv.x<=-2.:
    cloth+=1
    if uv.x==-2.: pins+=1
   var color=geometry[Mesh.ARRAY_COLOR][i]
   if color.a>.915 and color.a<.93: panes+=1
   if color.a>.635 and color.a<.69 and geometry[Mesh.ARRAY_VERTEX][i].z>1.6:
    roof[color.to_html(false)]=true
  check(pins>0 and cloth>pins and panes>0,kind+" has anchored cloth and glazed windows")
  check(mesh.get_surface_count()==1 and mesh.surface_get_array_len(0)==world.kit[kind+"5"].surface_get_array_len(0),kind+" shares one silhouette across factions")
  if kind!="palace": roof_colors[hash(roof)]=true
 check(roof_colors.size()==3,"Production roof palettes are distinct from above")
 var span=world.kit.bridge2
 var fixtures=span.surface_get_arrays(0)
 var sockets={}
 for i in fixtures[Mesh.ARRAY_COLOR].size():
  if absf(fixtures[Mesh.ARRAY_COLOR][i].a-.94)<.004:
   var lamp=fixtures[Mesh.ARRAY_VERTEX][i]
   sockets[Vector2(signf(lamp.x),signf(lamp.z))]=true
 check(sockets.size()==4 and is_equal_approx(span.get_aabb().size.x,9.06),"Four lit panes per span and no gap between adjacent bridge decks")
 var ears=world.kit.wheat0.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2]
 check(ears!=null and ears[0]==Vector2(0,1),"Crop uses wind without static occlusion")
 var art=g.hud.art
 var tiles=art.relics+art.spells
 var regions=[]
 for tile in tiles:
  if Rect2(Vector2.ZERO,tile.atlas.get_size()).encloses(tile.region) and tile.region not in regions:
   regions.append(tile.region)
 check(art.relics.size()==4 and art.spells.size()==4 and regions.size()==8,"Relic and spell artwork uses eight distinct cells")
 check(g.hud.offer_bonus(0,[])=="+20%" and g.hud.offer_bonus(0,["Power"])=="+10%","Power preview reflects preceding slots")
 check(g.hud.offer_bonus(1,["Power"])=="+550" and g.hud.offer_bonus(1,["Vitality"])=="+320","Vitality preview reflects preceding slots")
 check(g.hud.ShooterHUD.option(g.sim.u[1],9,3)[2]=="−30% magic","Armory shows bracelet resistance")
 var icons=g.hud.icons
 var sheet=icons.sheet
 var valid=sheet!=null and sheet.get_size()==Vector2(512,512)
 for key in icons.strokes:
  valid=valid and icons.regions.has(key) and Rect2(Vector2.ZERO,sheet.get_size()).encloses(icons.regions[key])
 for i in 4:
  var region=icons.regions["site"+str(i)]
  valid=valid and Rect2(Vector2.ZERO,sheet.get_size()).encloses(region)
 check(valid,"Every command glyph and resource icon fits the shared atlas")
 check_hud(g)
 var near:Array[Vector2]=[Vector2(2.49,-3)]
 var edge:Array[Vector2]=[Vector2(2.5,-3)]
 check(world.obscures(Vector2.ZERO,near,2.5) and not world.obscures(Vector2.ZERO,edge,2.5),"Canopy clearance has a strict boundary")
 check(world.ground_cover.size()>1 and world.ground_cover.size()<=600,"Ground cover uses bounded patches")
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
 var turf=world.pasture
 check(turf.multimesh.instance_count==289 and turf.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"Close grass uses one bounded shadow-free batch")
 check(turf.paint.get_shader_parameter("trails")==world.meadow.get_shader_parameter("trails"),"Grass and roads share their exclusion field")
 var pixels=world.range_map.get_image()
 var clear=true
 for x in range(0,1024,4):
  var dx=(x+.5)*44./1024.-22.
  var toe=-56.+8.*maxf(0.,1.-absf(absf(dx)-15.)/5.)
  for y in range(ceili((toe+68.)*512./22.),512,3):
   if pixels.get_pixel(x,y).r>.005: clear=false
 check(clear,"Alpine relief stays behind the playable den boundary")
 var dense=0
 var coarse=0
 for patch in world.ranges: dense+=patch.mesh.get_faces().size()
 for patch in world.low_ranges: coarse+=patch.mesh.get_faces().size()
 check(world.low_ranges.size()==world.ranges.size() and coarse>0 and coarse*5<dense,"Potato skyline keeps coverage under a fifth of the triangle count")
 check_magic_sight(world,m)
 var ShipModel=preload("res://ship_model.gd")
 var hull=ShipModel.build(world,{k="transport",t=0,p=Vector2.ZERO})
 var second=ShipModel.build(world,{k="transport",t=0,p=Vector2.ONE})
 var escort=ShipModel.build(world,{k="warship",t=1,p=Vector2.ONE})
 check(hull.mesh==second.mesh and hull.mesh!=escort.mesh,"Shared ship geometry respects hull and faction")
 check(hull.mesh.get_surface_count()==1 and escort.mesh.get_surface_count()==1,"One surface per ship")
 var vessel={p=Vector2(3.,-5.),face=0.}
 var crest=ShipModel.sail(hull,vessel,20.,.1)
 var adjacent=ShipModel.sail(second,vessel,20.,.1)
 check(is_equal_approx(crest,adjacent) and hull.rotation.is_equal_approx(second.rotation),"Adjacent hulls follow the same swell")
 vessel.face=1.2
 ShipModel.sail(escort,vessel,20.,.1)
 check(escort.rotation.z<hull.rotation.z-.02,"A turning hull banks into the change of course")
 for ship in [hull,second,escort]: ship.free()
 var flyer=world.Veyra.new()
 world.add_child(flyer)
 flyer.assemble(world,true)
 var young={id=256,phase=1.2,wait=1.,hit=0.,face=1.}
 flyer.pose(m,young)
 var first=flyer.wings[0].rotation.z
 flyer.pose(m,young,.033,.033)
 check(absf(flyer.wings[0].rotation.z-first)>.001 and flyer.body.rotation.z<0.,"Hatchling banks and beats its wings between updates")
 young.wait=1.6
 flyer.pose(m,young)
 check(flyer.jaw.rotation.x>.32,"Hatchling opens its mouth as it attacks")
 flyer.free()
 var p=Vector2.ZERO
 var ally=m.spawn("soldier",0,p)
 var foe=m.spawn("archer",1,p+Vector2.RIGHT)
 g.zoom=45
 g.focus=p
 g.camera(.016)
 m.windup(m.u[6],p,4.,55.,1.)
 var spring=m.u.values().filter(func(site):return site.k=="water")[0]
 var towers=m.u.values().filter(func(unit):return unit.k=="tower" and unit.t==0 and unit.p.distance_to(m.u[3].p)<30.)
 var state=hash([m.u,m.banks,m.strikes,m.clock])
 g.zoom=23
 g.focus=towers[0].p
 g.camera(.016)
 g.set_graphics(3)
 world.render(m,g.me,.016)
 var crowns=world.tower_art.crowns
 check(crowns.size()==2 and crowns[0].get_faces().size()*3<crowns[1].get_faces().size(),"Distant watchtowers drop over two thirds of crown triangles")
 for tower in towers:
  var base=world.models[tower.id]
  check(base.get_node("Parapet").mesh==crowns[1],"Near watchtowers share detailed stonework")
  check(is_equal_approx(base.get_node("Sentry").position.y*base.scale.y,m.Garrison.deck(tower)),"Sentry remains aligned with deck")
 var mask=turf.grass_mask(world.water_sites)
 var center=Vector2i(spring.p)+m.Vale.Isles.HALF
 check(mask.get_pixelv(center).r==0. and m.Vale.Isles.surface.get_pixelv(center).r>0.,"Grass exclusion preserves spring navigation")
 check(world.models[spring.id].get_node("Rushes").visible,"Near springs display reeds at high detail")
 g.zoom=45
 g.camera(.016)
 world.render(m,g.me,.016)
 var deck=world.models[towers[0].id].get_node("Parapet")
 check(deck.mesh==crowns[0] and deck.mesh.get_surface_count()==1,"One inexpensive tower crown at strategic zoom")
 g.focus=p
 g.camera(.016)
 for level in [3,0,1,2,3]:
  g.set_graphics(level)
  for i in 128:
   world.impacts.splash(Vector3.ZERO,level)
   m.fx(p,p,Color.ORANGE,4.)
   m.fx(p-Vector2.RIGHT*6,p,Color.CYAN)
  world.render(m,g.me,.016)
  for t in 2:
   var watch=m.crowns[t].fort.watch
   var guard=world.models[watch[0]].champion_rig
   var expected="soldier" if level==0 else guard.HOUSEHOLD[m.crowns[t].race]
   check(guard.style==expected and world.models[watch[1]].body.mesh==guard.mesh.mesh,"Shared royal guard mesh for team %d tier %d"%[t,level])
  var plants=world.models[spring.id].get_node("Rushes")
  check(not plants.visible and plants.mesh==world.kit.spring_bank,"Wide zoom omits spring plants")
  var fx=world.impacts
  check(world.ocean.get_shader_parameter("chop")== (level>=2),"Ocean ripples follow the active tier")
  check(fx.cloud.custom_aabb.has_point(world.pos(m.Vale.LIMIT)),"Impact bounds cover the full archipelago")
  var active=fx.lights.filter(func(light): return light.visible)
  check(active.size()==(1 if level==3 else 0),"Only one light for overlapping blasts at full quality")
  check(fx.cloud.visible_instance_count==fx.BURSTS[level] and fx.lines.visible_instance_count==fx.TRAILS[level],"Bounded storm on "+g.GRAPHICS[level])
  check(fx.spray.visible_instance_count==fx.WAKES[level],"Footsteps share a capped spray batch on "+g.GRAPHICS[level])
  check(fx.spray.mesh.surface_get_array_len(0)==fx.SPRAY[level]*6 and fx.cloud.mesh.surface_get_array_len(0)==fx.CARDS[level]*6,"Particle geometry follows preset")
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
  for slot in ["wardrobe","portraits","court","veterans"]:
   var atlas=world.kit.king0.surface_get_material(0).get_shader_parameter(slot)
   check(atlas.get_width()==256 if level==0 else atlas.get_width()>=1024,slot+" resolution matches tier")
  check(world.meadow.get_shader_parameter("turf_diff").get_width()==(256 if level==0 else 1024),"Surface resolution matches tier")
  var field=world.meadow.get_shader_parameter("watershed")
  check(field==world.ocean.get_shader_parameter("watershed"),"Shallows and strand use the same coast")
  check(field==turf.paint.get_shader_parameter("watershed") and field==world.low_meadow.get_shader_parameter("watershed"),
   "Grass habitats follow the same drainage across quality changes")
  check(world.ocean.get_shader_parameter("seabed")==world.meadow.get_shader_parameter("soil_diff"),"Intertidal gravel shares the beach texture")
  var waves=world.ocean.get_shader_parameter("swell_map")
  check(waves==world.meadow.get_shader_parameter("swell_map"),"River caustics use the shared wave atlas across tiers")
  check(waves==world.daylight.mesh.material.get_shader_parameter("swell_map"),"Water and reflection rays share wave slopes")
  check(waves.get_width()==(256 if level==0 else 1024),"Wave field follows quality")
  var stonework=world.kit.king0.surface_get_material(0).get_shader_parameter("blocks_diff")
  var relief=world.kit.king0.surface_get_material(0).get_shader_parameter("blocks_nor_gl")
  check(relief.get_width()==(256 if level==0 else 1024),"Matching limestone relief follows quality")
  check(stonework.get_width()==(256 if level==0 else 2048),"Masonry detail follows quality")
  check(field.get_size()==(Vector2(576,420) if level==0 else Vector2(2304,1680)),"Catchment preserves the map aspect")
  check(world.meadow.get_shader_parameter("sward").get_width()==(256 if level==0 else 2048),"Meadow shadows follow quality")
  for tree in world.foliage_materials:
   check(tree.get_shader_parameter("simple_mask")== (level==0),"Canopy coverage channel follows tier")
   check(tree.get_shader_parameter("spray").get_width()==(256 if level==0 else 1024),"Leaf detail follows quality")
  var sunlight=world.daylight.mesh.material
  check(world.water_sites.size()==20 and sunlight.get_shader_parameter("springs")==world.water_sites,"All twenty water sites reach the shader")
  check(sunlight.get_shader_parameter("terrain_rays")== (level==3),"Tier-specific ray settings")
  check(hash([m.u,m.banks,m.strikes,m.clock])==state,"Graphics leave simulation unchanged")
  world.render(m,g.me,1.)
  check(fx.lights.all(func(light): return not light.visible),"Expired impacts release all lights")
  check(fx.cloud.visible_instance_count==0 and fx.lines.visible_instance_count==0 and fx.spray.visible_instance_count==0,"Burst, trail and wake slots expire")
 for i in 8:
  var source=p+Vector2.RIGHT*i*2.3
  m.fx(source,source,Color.ORANGE,2.)
 world.render(m,g.me,.016)
 check(world.impacts.lights.size()==3 and world.impacts.lights.all(func(light): return not light.shadow_enabled),"Blast lighting uses a fixed shadowless pool")
 world.render(m,g.me,1.)
 check(not turf.distant.is_visible_in_tree(),"Wide strategy skips the sparse grass layer")
 check(world.ground_cover.all(func(node): return not node.visible),"Wide strategy view skips tiny grass")
 g.focus=m.u[3].p
 g.camera(.016)
 world.render(m,g.me,.016)
 var soldier=world.models[ally.id]
 check(not world.label_units.has(ally),"Offscreen troops leave the HUD label list")
 check(not soldier.visible and not soldier.get_meta("instanced",false) and world.in_sight(ally.p),"Panning away skips distant troops without losing vision")
 g.focus=p
 g.camera(.016)
 world.render(m,g.me,.016)
 check(world.label_units.has(ally),"Instanced troops return to the HUD label list")
 check(soldier.get_meta("instanced",false),"Panning back restores the troop batch")
 check(icons.sheet==sheet,"Preset changes reuse the symbol atlas")
 for i in 25: world.adapt(.035)
 check(world.reduced and world.detail==1 and g.graphics==3,"Sustained slow frames shed detail")
 for i in 60: world.adapt(.016)
 check(world.reduced,"Brief recovery does not cause flicker")
 for i in 210: world.adapt(.016)
 check(not world.reduced and world.detail==3,"Sustained recovery restores the requested tier")
 for i in 25: world.adapt(.035)
 for i in 500: world.adapt(.028 if i%4==0 else .016)
 check(world.reduced,"Regular heavy frames prevent premature recovery")
 for i in 750: world.adapt(.028 if i%30==0 else .016)
 check(not world.reduced and world.detail==3,"An occasional slow tick allows recovery")
 world.quality(3)
 foe.p=Vector2(67,40)
 world.render(m,g.me,.016)
 check(not world.models[foe.id].visible and not world.models[foe.id].get_meta("instanced",false),"Fog removes stale batches")
 g.zoom=21
 g.camera(.016)
 world.render(m,g.me,.016)
 check(world.models[ally.id].visible and not world.models[ally.id].get_meta("instanced",false),"Zoom restores articulated troops")
 check(turf.distant.is_visible_in_tree() and not turf.visible,"Zoomed strategy uses only the sparse grass layer")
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
  check(turf.is_visible_in_tree()==(tier>=2),"Close pasture follows "+g.GRAPHICS[tier])
  check(woodland.visible==(tier>=2),"Understorey follows "+g.GRAPHICS[tier])
 world.cam.projection=Camera3D.PROJECTION_ORTHOGONAL
 world.render(m,g.me,.016)
 check(not woodland.visible,"Overhead camera skips understorey")
 check(not turf.visible,"Strategy view skips the perspective grass grid")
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
 check(brood.skin.get_shader_parameter("flying") and not rig.skin.get_shader_parameter("flying"),"Only hatchlings tuck the legs in flight")
 check(is_zero_approx(brood.skin.get_shader_parameter("settled")) and brood.contact==null,"Hatchlings retain flight pose without ground contact")
 check_veyra(rig,m,boss)
 for tier in [0,3]:
  g.set_graphics(tier)
  var armor=rig.skin.get_shader_parameter("carapace")
  check(armor==brood.skin.get_shader_parameter("carapace") and armor.get_width()==(256 if tier==0 else 2048),"Living dragons share plate detail after switching presets")
 check_particles(world,m)
 var mouth=world.dragon_mouth
 boss.wait=0.
 world.render(m,g.me,.016)
 check(mouth.is_finite() and mouth.distance_to(world.pos(boss.p))<7. and mouth.distance_to(world.dragon_mouth)>.1,"Fire origin follows the posed head")
 g.queue_free()
 await process_frame
 quit(failures)


func check_magic_sight(world,m):
 var point=Vector2.ZERO
 var units=m.u.values()
 var observer=m.u[0]
 var saved=observer.p
 var view=preload("res://team_view.gd").new()
 m.crowns[1].summit={p=point,ends=30.}
 for near in [true,false]:
  observer.p=point+Vector2.RIGHT*(m.sight_radius(observer)+m.Arcana.RANGE+(0. if near else 1.))
  world.sight.rebuild(m,units,0)
  world.arcana.terrain(world,m,units,0)
  var projected=view.build(m,0,[]).crowns[1].has("summit")
  check(projected==near and world.arcana.peaks[1].visible==projected,"Summit visibility agrees at the fog boundary "+str(near))
  check((world.arcana.height(point)>0.)==near,"Hidden summits do not affect local map picking "+str(near))
 m.crowns[1].erase("summit")
 observer.p=point
 var enemy=m.u[6]
 var original=enemy.duplicate(true)
 enemy.p=point+Vector2.RIGHT
 enemy.lineage=m.Roster.Race.ELF
 enemy.spell={slot=0,ends=4.,duration=4.,pulses=1,rad=1.,q=point}
 world.sight.rebuild(m,units,0)
 var client=view.build(m,0,[])
 world.forest_art.weather(world,client,0,false)
 var shower=world.forest_art.showers.get(1)
 check(shower!=null and shower.emitting and shower.get_node("Mist").visible and shower.scale.x==8.,"Visible remote rain draws at the advertised radius")
 enemy.spell.q=Vector2(59.,0.)
 client=view.build(m,0,[])
 world.forest_art.weather(world,client,0,false)
 check(shower!=null and not shower.emitting and not shower.get_node("Mist").visible,"Rain stops when the target leaves team vision")
 enemy.lineage=m.Roster.Race.HUMAN
 enemy.spell={slot=0,ends=20.,duration=20.,charge=5.,ticks=1,rad=0.,q=point}
 client=view.build(m,0,[])
 world.arcana.magic(world,client,0)
 var orb=world.arcana.spheres.get(3)
 check(orb!=null and orb.visible,"Visible drain draws a remote orb")
 enemy.spell.q=Vector2(59.,0.)
 world.arcana.magic(world,m,0)
 check(orb!=null and not orb.visible,"Host cannot see a drain orb beyond team vision")
 m.u[6]=original
 observer.p=saved
 world.arcana.terrain(world,m,units,0)

func check_particles(world,m):
 var fx=world.impacts
 var p=m.u[1].p
 var tint=[Color.GOLD,m.Dragon.FIRE,Color("7cdaff"),Color.AQUAMARINE,Color("d7a0ff")]
 var events=[]
 for c in tint: events.append([p,p,c,2.])
 events.append([m.Dragon.DEN,p,m.Dragon.FIRE,0.])
 events.append([p,p+Vector2.RIGHT,Color.CYAN,0.])
 events.append([p,Vector2(800,800),Color.ORANGE,3.])
 fx.render(world,[],0.,true,3)
 fx.render(world,events,.016,false,3)
 var styles=[]
 for burst in fx.bursts: styles.append(burst.style)
 check(events.is_empty() and styles==[0,1,2,3,4],"Visible effects retain separate styles and hidden impacts stay hidden")
 check(fx.trails.size()==2 and fx.trails[0].style==1,"Breath starts at the live dragon jaw")
 var socket=world.dragon_mouth
 var end=fx.trails[0].target
 world.dragon_mouth+=Vector3(.34,.22,.12)
 fx.render(world,[],.16,false,3)
 var line=fx.trails[0].pose
 check((line.origin+line.basis.z*.5).is_equal_approx(world.dragon_mouth),"Active breath follows the moving jaw")
 check((line.origin-line.basis.z*.5).is_equal_approx(end),"The strike point stays fixed when the jaw moves")
 check(fx.plumes.visible_instance_count==1 and fx.lights[0].position==world.dragon_mouth,"Breath and firelight follow the same visible socket")
 world.dragon_mouth=socket
 check(fx.trails.size()==1 and fx.trails[0].style==1,"Breath lingers after a normal trace fades")
 var volley=[]
 for i in 9: volley.append([m.Dragon.DEN,p,m.Dragon.FIRE,0.])
 fx.render(world,volley,.016,false,3)
 check(fx.plumes.visible_instance_count==3,"Overlapping jets respect the plume budget")
 fx.render(world,[],.016,false,0)
 check(fx.plumes.visible_instance_count==0 and fx.lines.visible_instance_count>0,"Potato keeps core breath without extra billows")
 world.dragon_mouth=Vector3.ZERO
 fx.render(world,[],.016,false,3)
 check(fx.lines.visible_instance_count==0 and fx.plumes.visible_instance_count==0,"Hidden jaw clears previous flame tracks")
 world.dragon_mouth=socket
 fx.splash(Vector3.ZERO,3)
 fx.render(world,[],.01,true,0)
 check(fx.spray.visible_instance_count+fx.cloud.visible_instance_count+fx.lines.visible_instance_count==0,"Leaving play releases all particle slots")


func check_hud(g):
 var h=g.hud
 check(h.bar_width(65.,.00000001)==1. and h.bar_width(42.,0.)==0.,"Near-empty health stays visible without a degenerate polygon")
 check(h.bar_width(65.,.5)==32.5 and h.bar_width(42.,1.5)==42.,"Health fills preserve fractional widths and cap at the frame")
 var sim=g.sim
 var king=sim.u[g.me]
 var north=Vector2.UP
 var facing=Basis(Vector3.UP,PI*.5)
 check(h.BattleHUD.bearing(north,Basis.IDENTITY)==Vector2.UP,"Squad arrows point ahead facing north")
 check(h.BattleHUD.bearing(north,facing).is_equal_approx(Vector2.RIGHT),"Squad bearings follow camera yaw")
 check(h.BattleHUD.bearing(Vector2.ONE,Basis(Vector3.RIGHT,-1.4)).is_equal_approx(Vector2.ONE.normalized()),"Overhead views preserve diagonal bearings")
 var totals=h.kingdom_totals(king,sim)
 check(totals.population==sim.Pop.census(sim,king.t),"Combined sidebar counts match population")
 h.refresh_frame()
 var start=h.drawn_at
 g.elapsed+=.01
 h.refresh_frame()
 check(h.drawn_at==start,"Stationary view retains commands within one tick")
 h._input(InputEventMouseMotion.new())
 h.refresh_frame()
 check(h.drawn_at>start,"Mouse movement refreshes tooltips immediately")
 g.elapsed+=.005
 g.world.cam.position.x+=.5
 h.refresh_frame()
 check(h.drawn_at==g.elapsed,"Moving camera immediately updates world labels")
 g.elapsed+=.005
 sim.clock+=.05
 h.refresh_frame()
 check(h.drawn_tick==sim.clock and h.drawn_at==g.elapsed,"Simulation tick refreshes HUD data")
 g.elapsed+=.1
 h.refresh_frame()
 check(h.drawn_at==g.elapsed,"A stalled clock still refreshes timeouts")

func check_veyra(rig,m,boss):
 var parts=rig.find_children("*","MeshInstance3D",true,false).filter(func(node): return node.material_override==rig.skin)
 var triangles=0
 var relief=false
 var channels={}
 var detail={}
 var folded_wings=0
 for node in parts:
  var mesh=node.mesh
  triangles+=maxi(mesh.surface_get_array_index_len(0),mesh.surface_get_array_len(0))/3
  var arrays=mesh.surface_get_arrays(0)
  if node.get_parent() in rig.wings:
   var rest=arrays[Mesh.ARRAY_CUSTOM0]
   var normals=arrays[Mesh.ARRAY_CUSTOM1]
   var count=arrays[Mesh.ARRAY_VERTEX].size()
   if rest!=null and normals!=null and rest.size()==count*3 and normals.size()==count*3:
    var span=0.
    var height=0.
    for i in count:
     span=maxf(span,absf(rest[i*3]))
     height=maxf(height,rest[i*3+1])
    check(span<4. and span>2.,"Resting wings gather against the body")
    check(height>6. if rig.wings[0]==node.get_parent() else height<4.,"Raised and tucked wrists have distinct resting heights")
    folded_wings+=1
  for pigment in arrays[Mesh.ARRAY_COLOR]:
   detail[roundi(pigment.a*10)]=true
  for shade in arrays[Mesh.ARRAY_TEX_UV2]:
   channels[roundi(shade.y)]=true
   if shade.x>.25: relief=true
 check(folded_wings==2,"Both wing meshes carry a complete resting pose and surface normals")
 check(parts.size()==5 and triangles<45000,"Veyra uses five mesh parts and %d triangles"%triangles)
 check(channels.has_all([-3,-2,-1,0,1]),"Mouth corners, jaw, skull, wings and torso retain distinct deformation channels")
 check(detail.size()==11 and relief,"Hide, eyes, lids, horn, teeth and plates retain pigment tags and baked occlusion")
 var time=m.clock
 var wait=boss.wait
 var stance=rig.body.transform
 var open=rig.jaw.rotation.x
 var folded=rig.wings[0].rotation.z
 var phase=rig.skin.get_shader_parameter("tail_phase")
 var mouth=rig.pose(m,boss)
 var spread=rig.skin.get_shader_parameter("fold")
 check(is_equal_approx(rig.skin.get_shader_parameter("gape"),open),"Mouth corners share the mandible angle")
 boss.wait=0.
 m.clock=m.Dragon.WAKE+.933
 rig.pose(m,boss)
 check(rig.skin.get_shader_parameter("blink")>.98,"Veyra closes her lids during the fast blink")
 check(open-rig.jaw.rotation.x>.27,"Breath opens the jaw more than 15 degrees beyond idle")
 m.clock=m.Dragon.WAKE+1.24
 var idle=rig.pose(m,boss)
 check(absf(rig.jaw.rotation.x)<.035 and rig.skin.get_shader_parameter("fold")>spread+.25,"Jaw settles closed as the wing fingers draw back")
 check(rig.skin.get_shader_parameter("blink")<.01,"Lids reopen after the blink")
 check(rig.skin.get_shader_parameter("neck_shift").is_equal_approx(rig.skull.position-rig.NECK),"Neck deformation tracks the skull")
 check(rig.body.transform==stance and idle.distance_to(mouth)>.2,"Head moves independently of planted body")
 check(absf(rig.wings[0].rotation.z-folded)>.01 and rig.skin.get_shader_parameter("tail_phase")!=phase,"Shoulder sweep and tail phase advance")
 m.clock=time
 boss.wait=wait
 check(rig.pose(m,boss).is_equal_approx(mouth),"Repeating the same simulation time restores the same breath socket")
 var warning={side=2,p=boss.p+Vector2.DOWN*2.5,r=m.Dragon.BREATH_RADIUS,ends=time}
 m.strikes.append(warning)
 var origin=Vector3(boss.p.x,0.,boss.p.y)
 var tucked=rig.pose(m,boss)
 check(tucked.distance_to(origin)<mouth.distance_to(origin)-.9,"Close breath bends toward the first warning")
 m.strikes.erase(warning)
 check(rig.pose(m,boss).is_equal_approx(mouth),"Seeking clears residual close-strike tracking")
 m.raid.fight=false
 rig.pose(m,boss)
 var low=rig.skull.position
 check(is_equal_approx(rig.skin.get_shader_parameter("settled"),1.),"Veyra folds her mantle at rest")
 m.raid.fight=true
 rig.pose(m,boss,.033)
 var settling=rig.skin.get_shader_parameter("settled")
 check(settling>0. and settling<1.,"Wings unfurl gradually on aggro")
 boss.wait=0.
 rig.pose(m,boss)
 check(rig.skull.position.y>low.y+.5 and is_zero_approx(rig.skin.get_shader_parameter("settled")),"Combat raises the head and clears the resting wing pose")
 boss.wait=wait
 rig.pose(m,boss)

func shooter_art(model,a):
 check(model.props.size()==9 and model.carried.size()==9,"Every Shooter slot has a held and world model")
 for key in ["tooling","scroll","vault","skyline"]:
  check(model.paint.get_shader_parameter(key)!=null,"First-person surface binds "+key)
 a.shot_at=10.
 model.set_detail(3)
 for slot in model.props.size():
  a.weapon=slot
  model.style(a,10.02,.016)
  var prop=model.props[slot]
  var data=prop.mesh.surface_get_arrays(0)
  var carried=model.carried[slot].surface_get_arrays(0)
  var open=false
  var shaded=false
  for color in data[Mesh.ARRAY_COLOR]:
   if color.a<.7: shaded=true
   if color.a>.97: open=true
   if open and shaded: break
  check(open and shaded,"Baked first-person contact shadows "+str(slot))
  var no_flash=true
  for uv in carried[Mesh.ARRAY_TEX_UV]:
   if uv.x==9.: no_flash=false
  check(no_flash and carried[Mesh.ARRAY_VERTEX].size()<data[Mesh.ARRAY_VERTEX].size(),"No camera hand or burst geometry in world slot "+str(slot))
  check(prop.visible and model.props.filter(func(x): return x.visible).size()==1,"Only selected Shooter slot renders "+str(slot))
  check(prop.mesh.get_surface_count()==1 and prop.material_override==model.paint,"Held item uses one shared paint surface "+str(slot))
  check(model.halo.visible==(slot not in [2,3,6]),"Transient light is limited to firing slots "+str(slot))
 a.weapon=0
 model.style(a,10.3,.016)
 check(not model.halo.visible,"Transient light clears after the shot")
 model.set_detail(0)
 model.style(a,10.02,.016)
 check(not model.halo.visible and not model.detailed,"Low detail skips the glow pass")
 model.set_detail(3)
