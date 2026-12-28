extends "res://tests/suite.gd"

func _initialize(): run.call_deferred()

# Faction colours can split otherwise shared corners. Compare the actual
# oriented triangles, independent of index order and palette seams.
func triangle_counts(mesh):
 var arrays=mesh.surface_get_arrays(0)
 var points=arrays[Mesh.ARRAY_VERTEX]
 var indices=arrays[Mesh.ARRAY_INDEX]
 var counts={}
 for i in range(0,indices.size(),3):
  var face=[points[indices[i]],points[indices[i+1]],points[indices[i+2]]]
  counts[face]=counts.get(face,0)+1
 return counts

func check_hardwoods(world):
 for key in ["tree","maple","coppice","copper"]:
  var arrays=world.kit[key+"2"].surface_get_arrays(0)
  var uv=arrays[Mesh.ARRAY_TEX_UV]
  var points=arrays[Mesh.ARRAY_VERTEX]
  var indices=arrays[Mesh.ARRAY_INDEX]
  var pairs={}
  var grain=0
  var mapped=true
  for vertex in uv:
   if vertex.x>=-1.5: continue
   var axis=vertex+Vector2(3.,1.)
   mapped=mapped and axis.length_squared()<=1.001
   grain+=1
  check(grain>100 and mapped,key+" retains unit-length branch grain after baking")
  var mask=arrays[Mesh.ARRAY_TEX_UV2]
  check(mask and mask.count(Vector2.DOWN)==points.size(),key+" applies crown growth to both wood and leaves")
  var slender=0
  for i in range(0,indices.size(),3):
   var a=indices[i]
   var b=indices[i+1]
   var c=indices[i+2]
   if uv[a].x<0.: continue
   # Longest edge divided by its altitude measures how far a spray
   # collapses when the twig turns along the width of the original card.
   var ab=points[b]-points[a]
   var bc=points[c]-points[b]
   var ca=points[a]-points[c]
   var longest=maxf(ab.length_squared(),maxf(bc.length_squared(),ca.length_squared()))
   if longest>=6.*ab.cross(bc).length(): slender+=1
   var root=Vector3.ZERO
   var count=0
   for j in [a,b,c]:
    if uv[j].y==0.:
     count+=1
     root+=points[j]
   if count==2:
    var twig=root.snapped(Vector3.ONE*.001)
    pairs[twig]=pairs.get(twig,0)+1
  check(slender==0,key+" keeps leaf triangles below a six to one aspect ratio")
  var forked=pairs.values().count(2)
  check(forked>=600 and indices.size()>points.size(),key+" uses indexed paired shoots on shared twig roots")
 for key in ["grove2","autumn2"]:
  var mesh=world.kit[key]
  check(mesh.surface_get_array_len(0)<2500,key+" keeps the low detail canopy")

func check_curtain(world):
 var mesh=world.kit.curtain2.surface_get_arrays(0)
 var points=mesh[Mesh.ARRAY_VERTEX]
 var colors=mesh[Mesh.ARRAY_COLOR]
 var exposed=0
 var tagged=0
 for i in points.size():
  if points[i].y<=4.33: continue
  exposed+=1
  if colors[i].a>.407 and colors[i].a<.421: tagged+=1
 check(exposed>0 and exposed==tagged,"Every battlement cap and support shares the erosion mask")
 var trim=preload("res://render/ramparts.gd").new()
 trim.roofs.begin(Mesh.PRIMITIVE_TRIANGLES)
 for side in [-1.,1.]:
  for x in [77.,83.,89.,95.]:
   for end in [-1.,1.]:
    trim.arcade(Vector3(x+end*1.71,0.,9.*side),Vector3.FORWARD*side)
 var arrays=trim.roofs.commit_to_arrays()
 var glazing=0
 var oak=0
 var clear=true
 for point in arrays[Mesh.ARRAY_VERTEX]:
  if absf(point.z)<7.8 or absf(point.z)>9.: clear=false
 for color in arrays[Mesh.ARRAY_COLOR]:
  if color.a>.915 and color.a<.93: glazing+=1
  if absf(color.a-.6)<.01: oak+=1
 check(glazing>0 and oak>0 and glazing+oak==16*36,"Each bay has six shutter boards or leaded panes")
 check(clear and arrays[Mesh.ARRAY_VERTEX].size()<=16*720,"Window trim stays within the footing and triangle budget")

func check_aprons(world):
 var landscape=world.Landscape.new()
 var saved=landscape.rng.state
 var s=SurfaceTool.new()
 s.begin(Mesh.PRIMITIVE_TRIANGLES)
 s.set_smooth_group(-1)
 var half_span=world.kit.bridge2.get_aabb().size.x*.5
 landscape.bridge_aprons(s,half_span)
 check(saved==landscape.rng.state,"Bridge dressing leaves world random state intact")
 s.generate_normals()
 var mesh=s.commit_to_arrays()
 var points=mesh[Mesh.ARRAY_VERTEX]
 var normals=mesh[Mesh.ARRAY_NORMAL]
 for side in [-1.,1.]:
  var deck=0
  var toe=0
  for j in points.size():
   var p=points[j]
   if side*p.x<half_span-.04 or normals[j].y<.9: continue
   if side*p.x<half_span and p.y>=.05: deck+=1
   if side*p.x>half_span+.22 and p.y<.02: toe+=1
  check(deck>20 and toe>20,"Dressed paving slopes into the approach "+str(side))

func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.pick=3
 g.start("solo",false)
 var world=g.world
 check_hardwoods(world)
 check_aprons(world)
 check_curtain(world)
 for key in ["canopy","water","ford_foam","meadow","low_ground","veil","daylight","pageant","ejecta","pulse","fallen_keep","masonry_fall","masonry_dust","keep_smoke","hit_light",
  "enamel","field","lingering","arcana_glow","telegraph","tracer",
  "pasture","construction","summit","hero_contact","reaction","troop_contact","foundation_skirt","footprints","carpentry"]:
  var shader=load("res://render/shaders/"+key+".gdshader")
  check(not shader.get_shader_uniform_list().is_empty(),key+" shader compiles with its includes")
 var fixed_ivy=0
 for child in world.extras.get_children():
  if not child is MeshInstance3D or not child.mesh: continue
  if child.mesh.surface_get_material(0)!=world.kit.tree2.surface_get_material(0): continue
  var channels=child.mesh.surface_get_arrays(0)
  var anchors=channels[Mesh.ARRAY_TEX_UV2]
  if anchors and anchors.count(Vector2.RIGHT)==channels[Mesh.ARRAY_VERTEX].size(): fixed_ivy+=1
 check(fixed_ivy==2,"Both castle ivy meshes stay anchored during canopy deformation")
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
  var clear_rails=true
  var cap_faces=0
  var footing_faces=0
  var lime=false
  for i in geometry[Mesh.ARRAY_VERTEX].size():
   var uv=geometry[Mesh.ARRAY_TEX_UV][i]
   if uv.x<=-2.:
    cloth+=1
    if uv.x==-2.: pins+=1
   var color=geometry[Mesh.ARRAY_COLOR][i]
   if uv.x==-1.:
    var edge=geometry[Mesh.ARRAY_VERTEX][i]
    if absf(edge.x)>1.8 and edge.y<2.32 and absf(edge.z)<.52 and absf(edge.x)<2.: clear_rails=false
   if absf(uv.x-.35)<.002 and absf(color.a-.4)<.005: cap_faces+=1
   if absf(uv.x-.25)<.002 and absf(color.a-.4)<.005:
    var point=geometry[Mesh.ARRAY_VERTEX][i]
    if point.y<.30 and (absf(point.x)>1.99 or absf(point.z)>1.58): footing_faces+=1
   if absf(color.a-.38)<.005: lime=true
   if color.a>.915 and color.a<.93: panes+=1
   if color.a>.635 and color.a<.69 and geometry[Mesh.ARRAY_VERTEX][i].z>1.6:
    roof[color.to_html(false)]=true
  check(pins>0 and cloth>pins and panes>0,kind+" has anchored cloth and glazed windows")
  if kind in world.Architecture.HALLS:
   check(clear_rails,kind+" side pennants clear the wooden frame")
   check(cap_faces>=32,kind+" has four wall caps for unfinished courses")
   check(footing_faces>=112 and lime,kind+" has projecting stone faces and separate lime-washed infill")
  var shape=triangle_counts(mesh)
  var same_shape=not shape.is_empty()
  for variant in 6:
   var other=world.kit[kind+str(variant)]
   same_shape=same_shape and other.get_surface_count()==1 and triangle_counts(other)==shape
  check(same_shape,kind+" shares one silhouette across factions")
  if kind!="palace": roof_colors[hash(roof)]=true
 check(roof_colors.size()==3,"Production roof palettes are distinct from above")
 var span=world.kit.bridge2
 var fixtures=span.surface_get_arrays(0)
 var bevels=0
 for corner in fixtures[Mesh.ARRAY_VERTEX]:
  if corner.y>.021 and corner.y<.047 and absf(corner.z)<2.2: bevels+=1
 check(bevels>300,"Bridge flagstones have recessed joints across the walking surface")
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
 var gravel_vertices=0
 for item in world.grasses.get_children():
  if not item is MeshInstance3D or not item.mesh: continue
  var finish=item.get_active_material(0)
  if finish is ShaderMaterial and finish.shader==preload("res://render/shaders/riverstone.gdshader") and finish.get_shader_parameter("roadside"):
   gravel_vertices+=item.mesh.surface_get_array_len(0)
 print("Roadside gravel vertices ",gravel_vertices)
 check(gravel_vertices>0 and gravel_vertices<=400*5*54,"Roadside gravel has a distinct dry finish within six sides per stone")
 var spring_colors=world.kit.water0.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
 var wet_stones=0
 var pool_faces=0
 for tint in spring_colors:
  if tint.a>.057 and tint.a<.071: wet_stones+=1
  if tint.a>.107 and tint.a<.125: pool_faces+=1
 check(wet_stones>0 and pool_faces>0 and world.KitMeshes.surface_type("mountain","746d61")==0.,"Spring stone, pool and dry mountain have independent finishes")
 var froth=world.extras.get_node("FordFoam")
 var ribbon=froth.mesh.surface_get_arrays(0)
 var water_edge=true
 for v in ribbon[Mesh.ARRAY_VERTEX]:
  if absf(v.y-.007)>.0001 or absf(absf(v.z)-15.)>3.6: water_edge=false
 check(water_edge and ribbon[Mesh.ARRAY_VERTEX].size()>24,"Whitewater meets the ford stones at the waterline")
 check(ribbon[Mesh.ARRAY_INDEX].size()==3*ribbon[Mesh.ARRAY_VERTEX].size() and froth.mesh.get_surface_count()==1,"One indexed batch wraps the stepping stones")
 var banks=get_nodes_in_group("riverbank")
 var bounded=banks.size()==4
 for bank in banks:
  bounded=bounded and bank.mesh.get_aabb().size.z<27. and bank.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 check(bounded,"Reeds and lilies are culled in short river sections without shadow draws")
 check(world.low_meadow.get_shader_parameter("noise_map")==world.daylight.mesh.material.get_shader_parameter("clouds"),"Both skies share the meadow cloud field")
 var turf=world.pasture
 check(turf.multimesh.instance_count==289 and turf.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"Close grass uses one bounded shadow-free batch")
 check(turf.paint.get_shader_parameter("trails")==world.meadow.get_shader_parameter("trails"),"Grass and roads share their exclusion field")
 var far_map=world.meadow.get_shader_parameter("skyline")
 var hills=far_map.get_image()
 var base_covered=true
 var sky_clear=true
 for column in range(0,hills.get_width(),7):
  base_covered=base_covered and hills.get_pixel(column,hills.get_height()-2).a>.99
  sky_clear=sky_clear and hills.get_pixel(column,0).a<.01
 check(base_covered and sky_clear,"Forest panorama covers the horizon and leaves the open sky clear")
 check(world.cam.environment.sky.sky_material.get_shader_parameter("skyline")==far_map,"Sky and river share the distant ridge texture")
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
 var ShipModel=preload("res://render/ship_model.gd")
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
 check(world.blade_material.get_shader_parameter("land_scatter")==true,"Land scatter respects standing water")
 var aquatic=world.kit.spring_bank.surface_get_material(0)
 var leaves=world.kit.spring_bank.surface_get_arrays(0)
 var pad_centres=0
 var pad_edges=0
 var pebbles=0
 for coord in leaves[Mesh.ARRAY_TEX_UV]:
  if coord.x>2.5: pebbles+=1
  if coord==Vector2.ZERO: pad_centres+=1
  elif coord.length_squared()<1.1: pad_edges+=1
 check(aquatic.get_shader_parameter("aquatic") and not world.blade_material.get_shader_parameter("aquatic"),"Aquatic shading stays off land scatter")
 check(pebbles==17*5*54 and world.kit.spring_bank.get_surface_count()==1,"Spring gravel stays within the single aquatic draw")
 check(pad_centres==7*23 and pad_edges==2*pad_centres,"Only seven lily pads carry radial vein coordinates")
 check(not aquatic.get_shader_parameter("land_scatter"),"Aquatic plants survive inside the water mask")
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
   var watchman=world.models[watch[0]]
   var stature=watchman.scale.y/[1.,1.1,.87][m.crowns[t].race]
   check(stature>.99 and stature<1.08,"Watch stature follows the realm proportions")
   if level>0: check(watchman.ground_shadow!=null,"Guard shadow follows both boots")
   var expected="soldier" if level==0 else guard.HOUSEHOLD[m.crowns[t].race]
   check(guard.style==expected and world.models[watch[1]].body.mesh==guard.mesh.mesh,"Shared royal guard mesh for team %d tier %d"%[t,level])
  var plants=world.models[spring.id].get_node("Rushes")
  check(not plants.visible and plants.mesh==world.kit.spring_bank,"Wide zoom omits spring plants")
  var fx=world.impacts
  check(world.ocean.get_shader_parameter("chop")== (level>=2),"Ocean ripples follow the active tier")
  check(fx.cloud.custom_aabb.has_point(world.pos(m.Vale.LIMIT)),"Impact bounds cover the full archipelago")
  var active=fx.lights.filter(func(light): return light.visible)
  if level>0:
   check(world.cam.far==112. and world.sun.directional_shadow_mode==DirectionalLight3D.SHADOW_ORTHOGONAL,"Command view fits the board into one shadow map")
   check(world.sun.directional_shadow_max_distance>=90.,"Wide view keeps shadows beyond the board centre")
  check((world.flash.get_shader_parameter("source_point").w>0.)==(level==3),"Hit rim uses the visible light pool")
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
  var atlas=world.kit.king0.surface_get_material(0).get_shader_parameter("wardrobe")
  check(atlas.get_layers()==4,"Character materials, veterans, court and portraits share one sampler")
  check(atlas.get_width()==(256 if level==0 else 1254),"Character texture resolution matches tier")
  var normals=world.meadow.get_shader_parameter("ground_normals")
  check(normals.get_layers()==3 and normals.get_width()==(256 if level==0 else 1024),"Ground normal layers follow quality")
  check(world.meadow.get_shader_parameter("turf_diff").get_width()==(256 if level==0 else 1024),"Surface resolution matches tier")
  var field=world.meadow.get_shader_parameter("watershed")
  check(field==world.ocean.get_shader_parameter("watershed"),"Shallows and strand use the same coast")
  check(field==turf.paint.get_shader_parameter("watershed") and field==world.low_meadow.get_shader_parameter("watershed"),
   "Grass habitats follow the same drainage across quality changes")
  check(world.ocean.get_shader_parameter("seabed")==world.meadow.get_shader_parameter("soil_diff"),"Intertidal gravel shares the beach texture")
  var disturbed=world.impacts.clods.mesh.surface_get_material(0)
  var fragment_map=disturbed.get_shader_parameter("cliff_diff")
  check(fragment_map!=null and fragment_map==world.kit.armory0.surface_get_material(0).get_shader_parameter("cliff_diff"),"Broken pavers share stone grain at tier "+str(level))
  check(disturbed.get_shader_parameter("city_offset")==world.meadow.get_shader_parameter("city_offset"),"Ejected stone follows the mirrored town offset")
  for slot in ["soil_diff","ground_normals","turf_diff"]:
   var soil=disturbed.get_shader_parameter(slot)
   check(soil!=null and soil==world.meadow.get_shader_parameter(slot),"Displaced earth shares "+slot+" across tiers")
  var bed=world.meadow.get_shader_parameter("riverbed")
  check(bed!=null and bed==world.kit.king0.surface_get_material(0).get_shader_parameter("riverbed"),"The river and springs share one submerged gravel texture")
  check(bed.get_width()==(256 if level==0 else 2048),"Riverbed texture follows quality changes")
  var waves=world.ocean.get_shader_parameter("swell_map")
  check(waves==world.meadow.get_shader_parameter("swell_map"),"River caustics use the shared wave atlas across tiers")
  check(waves==world.daylight.mesh.material.get_shader_parameter("swell_map"),"Water and reflection rays share wave slopes")
  check(waves.get_width()==(256 if level==0 else 1024),"Wave field follows quality")
  var outcrop=world.kit.mountain0.surface_get_material(0)
  check(outcrop.shader.resource_path.ends_with("outcrop.gdshader") and world.kit.mountain2==world.kit.mountain0,"All mountain variants use the shared weathered surface")
  check(outcrop.get_shader_parameter("cliff_diff").get_width()==(256 if level==0 else 1024),"Outcrop detail follows the selected graphics tier")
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
  check(world.flash.get_shader_parameter("source_point")==Vector4.ZERO,"Expired light clears direction from later hit flashes")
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
 var reserve=m.spawn("soldier",1,p+Vector2(.4,.2))
 world.render(m,g.me,.016)
 var batched=world.models[reserve.id]
 check(batched.has_meta("instanced") and batched.last_site==reserve.p,"Batch tracks the latest visible position")
 m.hurt(m.u[3],reserve,reserve.cap*10.)
 world.render(m,g.me,.016)
 check(batched.visible and not batched.has_meta("instanced") and batched.collapse!=null,"A visible batch casualty transfers to a falling rig")
 check(not world.models.has(reserve.id) and world.departures.size()==1,"Only one body remains after the batch transfer")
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
 check_settlement(world)
 var mouth=world.dragon_mouth
 boss.wait=0.
 world.render(m,g.me,.016)
 check(mouth.is_finite() and mouth.distance_to(world.pos(boss.p))<7. and mouth.distance_to(world.dragon_mouth)>.1,"Fire origin follows the posed head")
 g.begin(0)
 g.sound.enabled=true
 m.winner=0
 g.play_effects()
 var ending=g.result_time
 g.camera(.016)
 check(g.results.display.layers==1,"Victory enables the sky bursts")
 var start_view=world.cam.transform
 var focus=g.focus
 var keep=m.Fort.point(m.winner,m.Fort.KEEP)
 check(world.cam.projection==Camera3D.PROJECTION_PERSPECTIVE and world.cam.is_position_in_frustum(world.pos(keep,4.)),"Results frame the winning stronghold")
 g.elapsed+=5.
 g.camera(.016)
 check(g.results.display.layers==0,"Expired trails stop rendering")
 var sitter=g.results.sitter
 check(is_instance_valid(sitter) and sitter.visible and sitter.get_parent()==world.cam,"Results frame a separate hero with the closing camera")
 var before_pose=sitter.transform
 var final_view=world.cam.transform
 check(start_view!=final_view and world.cam.is_position_in_frustum(world.pos(keep,4.)),"Camera approaches the keep during the reveal")
 g.elapsed+=3.
 g.camera(.016)
 check(g.results.sitter==sitter and sitter.transform!=before_pose,"The same portrait stays animated after the camera settles")
 check(final_view==world.cam.transform and g.focus==focus,"Closing shot settles without moving the player's focus")
 var cue=g.sound.voices[g.sound.LOCAL-1]
 check(ending>=0. and cue.stream==g.sound.samples.triumph,"Victory plays the rising cadence")
 g.elapsed+=1.
 g.play_effects()
 check(g.result_time==ending,"Repeated end snapshots do not restart the celebration")
 # Let the audio driver consume each cue before replacing its stream.
 # Starting another match in this frame would also play the intro cue.
 await create_timer(.12).timeout
 g.sound.enabled=false
 g.begin(4)
 g.sound.enabled=true
 g.play_effects()
 check(cue.stream==g.sound.samples.lament,"Losing team hears the descending cadence")
 await create_timer(.12).timeout
 g.sound.enabled=false
 g.begin(1)
 m.winner=1
 g.camera(.016)
 world.render(m,g.me,.016)
 var other=world.pos(m.Fort.point(1,m.Fort.KEEP),4.)
 check(not world.view_model.visible and world.cam.is_position_in_frustum(other),"First-person defeat shows the other keep with no foreground model")
 check(g.results.display.layers==0 and g.results.light.light_energy<1.,"Defeat suppresses fireworks and dims the keep")
 m.u[m.crowns[0].fort.keep].hp=0
 g.camera(.016)
 check(g.results.ruins.visible and world.cam.is_position_in_frustum(world.pos(keep,4.)),"Siege frames the fallen palace")
 var blocks=g.results.rubble.multimesh
 check(blocks.instance_count==448 and blocks.mesh.get_surface_count()==1,"Falling masonry shares one stone surface")
 # The dummy rendering driver returns identity on MultiMesh readback.
 # Decode the exact buffer uploaded to the live renderer instead.
 var data=preload("res://render/masonry_fall.gd").trajectories()
 var landed=data.size()==blocks.instance_count*16
 for j in range(0,data.size(),16):
  var start=Vector3(data[j+3],data[j+7],data[j+11])
  var delta=Vector3(data[j+12],data[j+13],data[j+14])
  var end=start
  for axis in 3:
   var k=j+axis*4
   end[axis]+=Vector3(data[k],data[k+1],data[k+2]).dot(delta)
  landed=landed and end.y>0. and end.y<start.y and blocks.custom_aabb.has_point(end)
 check(landed,"Masonry lands inside the courtyard above the ground")
 g.results.camera(world,1,1.65,false,true)
 check(g.results.dust.visible and g.results.dust.multimesh.instance_count==22,"Dust rises at the first landings")
 g.results.camera(world,1,5.,false,true)
 check(not g.results.dust.visible,"Settled debris releases its dust draw")
 check(g.results.display.mesh.get_surface_count()==1,"Result particles share one draw")
 g.sound.muted=true
 g.sound.enabled=false
 await create_timer(.25).timeout
 m.winner=-1
 g.begin(3)
 g.camera(.016)
 check(not is_instance_valid(g.results.sitter),"A new match hides the result hero and portrait lighting")
 check(not g.results.display.visible and not g.results.ruins.visible,"A new match hides the victory display")
 var effects=world.impacts
 effects.footfall(Vector3(24.,0.,4.),0.,true,3)
 effects.scorch(world,Vector2(24.,5.),2.,effects.Style.FIRE)
 effects.render(world,[],.016,false,3)
 check(effects.ground_marks.visible_instance_count>0 and effects.prints_mesh.visible_instance_count>0,"Rematch starts with a marked field in the old game")
 g.reset()
 check(effects.scars.is_empty() and effects.prints.is_empty() and effects.tracks.stamps.is_empty(),"Rematch discards old terrain history before a menu frame")
 check(effects.ground_marks.visible_instance_count==0 and effects.prints_mesh.visible_instance_count==0 and effects.terrain_count==0,
  "Rematch releases old marks and prints on the GPU")
 g.queue_free()
 await process_frame
 quit(failures)


func check_magic_sight(world,m):
 var point=Vector2.ZERO
 var units=m.u.values()
 var observer=m.u[0]
 var saved=observer.p
 var view=preload("res://net/team_view.gd").new()
 m.crowns[1].summit={p=point,ends=30.}
 for near in [true,false]:
  observer.p=point+Vector2.RIGHT*(m.sight_radius(observer)+m.Arcana.RANGE+(0. if near else 1.))
  world.sight.rebuild(m,units,0)
  world.arcana.terrain(world,m,units,0)
  world.formation.start(world.arcana.crowns)
  check(world.formation.contact_material.get_shader_parameter("summit_count")==int(near),"Only visible peaks deform contact patches "+str(near))
  check(world.pasture.paint.get_shader_parameter("summit_count")==int(near),"Grass follows visible terrain only "+str(near))
  var lifted=world.arcana.peaks[1].mesh.material
  for key in ["pavers_diff","trails","sward"]:
   check(lifted.get_shader_parameter(key)==world.meadow.get_shader_parameter(key),"Summit shares ground "+key)
  var projected=view.build(m,0,[]).crowns[1].has("summit")
  check(projected==near and world.arcana.peaks[1].visible==projected,"Summit visibility agrees at the fog boundary "+str(near))
  check((world.arcana.height(point)>0.)==near,"Hidden summits do not affect local map picking "+str(near))
 var sun_ray=world.formation.contact_material.get_shader_parameter("sun_ray")
 check(sun_ray.is_equal_approx(-world.sun.basis.z),"Foot contacts follow the directional light")
 var old_quality=world.requested
 var hill=world.arcana.peaks[1].mesh.material
 var debris=world.arcana.peaks[1].get_child(0).material_override
 var ledge=hill.get_shader_parameter("ledge")
 check(ledge==debris.get_shader_parameter("ledge") and ledge.get_width()==512,"Summit contact bake is shared by ground and stones")
 for receiver in [world.pasture.paint,world.formation.contact_material]:
  check(receiver.get_shader_parameter("ledge")==ledge,"Grass and contact shadows follow the same summit relief")
 for level in [0,3]:
  world.quality(level)
  for slot in ["shingle","cliff_diff","cliff_nor_gl"]:
   var expected=256 if level==0 else (2048 if slot=="shingle" else 1024)
   var map=hill.get_shader_parameter(slot)
   check(map==debris.get_shader_parameter(slot) and map.get_width()==expected,"Live rock detail matches across both surfaces "+slot+" "+str(level))
  for slot in ["soil_diff","ground_normals","pavers_diff","turf_diff","sward","watershed"]:
   var map=world.meadow.get_shader_parameter(slot)
   check(map==hill.get_shader_parameter(slot) and map==debris.get_shader_parameter(slot),"Live summit retains meadow map "+slot+" "+str(level))
 world.quality(old_quality)
 var chips=world.arcana.fragments
 var size=chips.surface_get_array_len(0)
 check(chips.get_surface_count()==1 and size<30000,"Summit shelves and fragments stay in a single bounded mesh")
 var mount=world.Gait.new()
 mount.position=Vector3(0,0,5)
 var slope=world.arcana
 slope.crowns=[m.crowns[1]]
 var radius=m.Arcana.RANGE
 var at=Vector2(2.1,-10.)
 var base=slope.height(at)
 var detail=world.detail
 observer.p=point
 world.sight.rebuild(m,units,0)
 for quality in [3,1,2]:
  world.detail=quality
  slope.terrain(world,m,units,0)
  var rise=slope.support(at)-base
  for receiver in [hill,world.pasture.paint,world.formation.contact_material]:
   check(receiver.get_shader_parameter("has_ledges")==slope.show_fragments,"Relief follows visible stone tier "+str(quality))
  if quality==3:
   var relief=hill.get_shader_parameter("ledge").get_image()
   var mismatch=0.
   var raised=0
   for z in range(5,512,13):
    for x in range(3,512,13):
     var sample=(Vector2(x,z)+Vector2.ONE*.5-Vector2.ONE*256.)*(2.*radius/512.)
     var rock_height=slope.support(sample)-slope.height(sample)
     if rock_height>.03: raised+=1
     mismatch=maxf(mismatch,absf(rock_height-.5*relief.get_pixel(x,z).a))
   check(raised>50 and mismatch<.002,"Baked ledges match the collision triangles to within two millimetres")
  check(rise>.19 if quality>=2 else is_zero_approx(rise),"Footing follows the visible rock tier "+str(quality))
  check(is_equal_approx(slope.height(at),base),"Cosmetic rocks preserve the terrain used for picking")
 world.detail=detail
 slope.terrain(world,m,units,0)
 var offset=Vector2(-27.,11.)
 slope.crowns=[{summit={p=offset}}]
 check(slope.support(offset+at)>base+.19 and slope.support(at)==0.,"Stone queries follow the summit in world space")
 slope.crowns=[m.crowns[1]]
 var cached=slope.support(at)
 for i in slope.SUPPORT_LIMIT+12: slope.support(Vector2(.001*i,3.))
 check(slope.support_cache.size()<=slope.SUPPORT_LIMIT and is_equal_approx(slope.support(at),cached),"Evicting old foot samples preserves exact support height")
 slope.show_fragments=false
 check(slope.support(at)==base,"Lower detail bypasses cached fragments immediately")
 slope.show_fragments=true
 var bounded=true
 var same_surface=true
 var crest_grade=0.
 var steep=0
 var peak_grade=0.
 var dx=Vector2(.63,0.)
 var dz=Vector2(0.,.63)
 var shoulder_min=INF
 var shoulder_max=-INF
 for j in 36:
  var shoulder=slope.height(Vector2.from_angle(TAU*j/36.)*radius*.66)
  shoulder_min=minf(shoulder_min,shoulder)
  shoulder_max=maxf(shoulder_max,shoulder)
  var ray=Vector2.from_angle(TAU*j/36.)
  # Sample equal areas at the scale of a mount's support span.
  for i in 100:
   var point_on_slope=ray*radius*sqrt((i+.5)/100.)
   var x=slope.height(point_on_slope+dx)-slope.height(point_on_slope-dx)
   var z=slope.height(point_on_slope+dz)-slope.height(point_on_slope-dz)
   var incline=atan(Vector2(x,z).length()/1.26)
   peak_grade=maxf(peak_grade,incline)
   if i<10: crest_grade+=incline
   if incline>.64: steep+=1
  for i in range(1,100):
   var h=slope.height(ray*radius*(i*.01))
   same_surface=same_surface and is_equal_approx(h,m.Arcana.elevation(m.crowns,ray*radius*(i*.01)))
   bounded=bounded and h>0. and h<=m.Arcana.HEIGHT
 print("Mount grade in radians, crest mean ",crest_grade/360.," steep samples ",steep," peak ",peak_grade)
 check(crest_grade/360.<.4,"Summit cap reduces the average grade under a standing mount")
 check(steep<360 and peak_grade<.73,"Most of the summit stays within the mount pitch limit")
 check(same_surface,"Camera and simulation follow the visible summit ledges")
 check(shoulder_max-shoulder_min>1.2,"Opposing shoulders break the circular summit silhouette")
 check(bounded and slope.height(Vector2.ZERO)==m.Arcana.HEIGHT,"Uplift stays above grade and below crest")
 check(slope.height(Vector2.RIGHT*radius)==0.,"Uplift meets the meadow at spell range")
 world.formation.align_mount(mount,slope)
 check(mount.rotation.x>.3 and mount.position.y>0.,"Mount pitches down along the visible slope")
 m.crowns[1].erase("summit")
 check(world.pos(point).y==0. and slope.support(at)==0.,"Expired terrain clears camera and foot height before the next visibility rebuild")
 slope.crowns.clear()
 check(slope.support(at)==0.,"Hidden or expired summits release foot support")
 world.formation.align_mount(mount,slope)
 check(is_zero_approx(mount.rotation.x),"Mount returns upright on level ground")
 mount.free()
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
 var quality=world.detail
 world.detail=3
 m.strikes.append({school=0,source=6,p=point,duration=1.,ends=m.clock+.5,r=4.})
 world.arcana.magic(world,m,0)
 var core=world.arcana.spheres[5]
 var trail=world.arcana.spheres[7]
 var lights=world.arcana.firelights
 check(core.visible and trail.visible and lights.size()==1 and lights[0]==core.position,"Flying fire lights its visible core")
 var axis=core.mesh.material.get_shader_parameter("wake")
 check((trail.position-core.position).normalized().is_equal_approx(axis),"The trailing plume follows the flight tangent")
 world.impacts.illuminate(3,Vector3.ZERO,0.,lights)
 check(world.impacts.lights[0].visible and world.impacts.lights[0].position==core.position,"Projectile borrows an existing light")
 world.impacts.illuminate(2,Vector3.ZERO,0.,lights)
 check(world.impacts.lights.all(func(light): return not light.visible),"Dropping quality releases projectile lighting")
 var spell=m.strikes.back()
 spell.p=enemy.p+Vector2.RIGHT*3.
 spell.ends=m.clock+.15
 world.arcana.magic(world,m,0)
 check(core.position.y-world.pos(spell.p).y>2.8,"Short cast clears a mounted silhouette on approach")
 spell.ends=m.clock
 world.arcana.magic(world,m,0)
 check(core.position.is_equal_approx(world.pos(spell.p,.45)),"A diving spell still lands on the resolution tick")
 enemy.p=Vector2(400.,400.)
 world.sight.rebuild(m,units,0)
 world.arcana.magic(world,m,0)
 check(not core.visible and not trail.visible and world.arcana.firelights.is_empty(),"A hidden caster leaves no flying light")
 m.strikes.pop_back()
 world.detail=quality
 world.field(0,point,4.,Color.CYAN,.35,false,false,true)
 var decal=world.fields[0].material_override
 check(decal.get_shader_parameter("friendly"),"Allied warnings use the thin timing edge")
 world.field(0,point,4.,Color.RED,.4,false)
 check(not decal.get_shader_parameter("friendly"),"A reused enemy warning restores the danger hatch")
 m.u[6]=original
 observer.p=saved
 world.arcana.terrain(world,m,units,0)

func check_settlement(world):
 var node=MeshInstance3D.new()
 node.mesh=world.kit.armory0
 node.position=Vector3(2.,0.,3.)
 node.scale=Vector3(.95,1.1,.95)
 var fx=world.impacts
 world.foundation_skirt(node,"foundation")
 var ground=node.get_child(0)
 check(ground.mesh.material.get_shader_parameter("working") and ground.mesh.material.get_shader_parameter("soil")!=null,"Construction sites expose disturbed soil")
 check(ground.mesh.material.get_shader_parameter("ground_normals")==world.meadow.get_shader_parameter("ground_normals"),"The building apron reuses the terrain normal map")
 var pasture=world.pasture
 pasture.plots.append(Vector2(28,12))
 for paint in world.cover_materials:
  if paint.shader==preload("res://render/shaders/field.gdshader"):
   check(paint.get_shader_parameter("plots")==pasture.paint.get_shader_parameter("surface"),"Scattered plants share the worksite mask")
 var mask=pasture.plot_mask(world.water_sites)
 pasture.update_plots(world.water_sites)
 check(pasture.last_plots.size()==1,"Visible worksites suppress grass")
 var center=Vector2i(28,12)+pasture.Isles.HALF
 check(mask.get_pixelv(center+Vector2i(-4,0)).r==1. and mask.get_pixelv(center+Vector2i(0,3)).r==1.,"Timber stacks and trestles clear the tall grass")
 check(mask.get_pixelv(center+Vector2i(3,3))==pasture.Isles.surface.get_pixelv(center+Vector2i(3,3)),"The plot leaves diagonal turf intact")
 pasture.update_plots(world.water_sites)
 check(pasture.last_plots.is_empty(),"Leaving a site restores the grass mask")
 var site={blueprint="armory",progress=.09}
 world.Architecture.construction(node,site,world.kit,3)
 for texture in ["cliff_diff","cliff_nor_gl"]:
  var map=node.material_override.get_shader_parameter(texture)
  check(map!=null and map==node.mesh.surface_get_material(0).get_shader_parameter(texture),"The construction plinth shares "+texture+" with finished stone")
 var timber=node.get_node("Scaffold")
 var fit=ground.mesh.material.get_shader_parameter("scaffold")
 var aligned=true
 for x in [-2.,0.,2.]:
  for z in [-2.,2.]:
   var post=timber.transform*Vector3(x,0.,z)
   var mark=Vector2(fit.x+x*fit.z,fit.y+z*fit.w)
   aligned=aligned and Vector2(post.x,post.z).is_equal_approx(mark)
 check(aligned,"All six soil marks follow the scaffold including asymmetric eaves")
 var copy=MeshInstance3D.new()
 copy.mesh=node.mesh
 world.foundation_skirt(copy,"foundation")
 check(copy.get_child(0).mesh==ground.mesh,"Matching foundations share a worksite material and plane")
 world.foundation_skirt(copy,"hall")
 var finished=copy.get_child(1).mesh.material
 check(not finished.get_shader_parameter("working") and finished!=ground.mesh.material,"Completed halls never inherit the construction traffic mask")
 copy.free()
 var frame=timber.mesh
 check(frame==world.kit.scaffold_site0 and frame==world.kit.scaffold_site1,"Early halls share the staged stone and boards across teams")
 check(node.material_override.get_shader_parameter("laying"),"The first lift exposes the rough bedding")
 var rings={}
 for uv in frame.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]:
  if uv.y< -1. and uv.x>0.: rings[uv]=true
 check(rings.size()>=8,"Saw cuts have a two-dimensional grain map around the octagonal rim")
 var triangles=frame.get_faces()
 var clear_bay=true
 for i in range(0,triangles.size(),3):
  var start=Vector3(-2.5,1.32,.77)
  if Geometry3D.segment_intersects_triangle(start,start+Vector3.RIGHT,triangles[i],triangles[i+1],triangles[i+2])!=null:
   clear_bay=false
   break
 check(clear_bay,"The lower scaffold tie clears the armory work bay")
 var drapery=0
 var roof_cloth=0
 for uv in node.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]:
  if uv.x< -1.5: roof_cloth+=1
  elif uv.x< -.5: drapery+=1
 check(drapery>0 and roof_cloth>0,"Wall banners and rooftop flags have separate completion masks")
 site.progress=.43
 world.Architecture.construction(node,site,world.kit,3)
 check(timber.mesh==frame,"The second lift waits for the supporting wall course")
 var low=node.material_override.get_shader_parameter("course")
 check(is_equal_approx(timber.scale.y*node.scale.y,1.),"Posts remain upright as the foundation rises")
 site.progress=.51
 world.Architecture.construction(node,site,world.kit,3)
 check(timber.mesh==world.kit.scaffold_armory0 and not node.material_override.get_shader_parameter("laying"),"The second lift consumes the first delivery and finishes the floor")
 triangles=timber.mesh.get_faces()
 var loft=false
 var open_bay=true
 for i in range(0,triangles.size(),3):
  var x=Vector3(-.85,2.59,.25)
  if Geometry3D.segment_intersects_triangle(x,x-Vector3.UP*.15,triangles[i],triangles[i+1],triangles[i+2])!=null: loft=true
  x.x=.83
  if Geometry3D.segment_intersects_triangle(x,x-Vector3.UP*.15,triangles[i],triangles[i+1],triangles[i+2])!=null: open_bay=false
 check(loft and open_bay,"Temporary boarding spans the roof ties while leaving the ladder side open")
 var ridge=false
 for i in range(0,triangles.size(),3):
  if Geometry3D.segment_intersects_triangle(Vector3(0.,4.3,.37),Vector3(0.,3.87,.37),triangles[i],triangles[i+1],triangles[i+2])!=null: ridge=true
 check(ridge,"The exposed roof has a ridge beam between the trusses")
 for fraction in [.58,.63,.71,.75]:
  site.progress=fraction
  world.Architecture.construction(node,site,world.kit,3)
  check(timber.mesh==world.kit.scaffold_armory0,"Trusses stay under the unfinished roof at "+str(fraction))
 for hall_key in world.Architecture.HALLS:
  var sample=MeshInstance3D.new()
  sample.mesh=world.kit[hall_key+"0"]
  world.Architecture.construction(sample,{blueprint=hall_key,progress=.49},world.kit,3)
  var eave=sample.material_override.get_shader_parameter("course")
  check(is_equal_approx(eave,2.175),hall_key+" reaches the bearing course before the rafters appear")
  sample.free()
  var fit_hall=world.Architecture.scaffold_fit(world.kit[hall_key+"0"].get_aabb())
  var frame_hall=world.kit["scaffold_"+hall_key+"0"]
  var aligned_roof=true
  var pairs=0
  for v in frame_hall.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
   if v.y<3.56: continue
   pairs+=1
   var px=v.x*fit_hall.z+fit_hall.x
   var pz=v.z*fit_hall.w+fit_hall.y
   if absf(pz)>1.701 or v.y+.95*absf(px)>4.32: aligned_roof=false
  check(pairs>32 and aligned_roof,hall_key+" trusses fit beneath the roof pitch and inside both gables")
 site.progress=.78
 world.Architecture.construction(node,site,world.kit,3)
 check(node.material_override.get_shader_parameter("course")>low and node.scale.y==1.,"Courses advance without compressing the roof")
 check(timber.mesh==world.kit.scaffold30 and timber.mesh.get_aabb().size.y>frame.get_aabb().size.y,"Work platforms rise as builders finish floors")
 site.progress=.96
 world.Architecture.construction(node,site,world.kit,3)
 check(not timber.visible,"Scaffold is removed before completion")
 site.progress=1.
 world.Architecture.construction(node,site,world.kit,3)
 check(not node.material_override,"Finished buildings restore lit windows and moving flags")
 var hall={k="armory",id=22,hp=100.,cap=100.}
 fx.start_smoke()
 fx.building_smoke(node,hall)
 check(fx.stacks==2,"Both forge pots have smoke")
 hall.hp=22.
 fx.start_smoke()
 fx.building_smoke(node,hall)
 check(fx.stacks==3,"Damaged hall adds structural smoke")
 for i in 30: fx.building_smoke(node,hall)
 check(fx.stacks==fx.smoke.instance_count,"Settlement smoke respects the batch limit")
 node.free()
 fx.start_smoke()
 var p=Vector2(24.,0.)
 fx.footfall(Vector3(33.,0.,0.),0.,true,3)
 fx.footfall(Vector3(33.,0.,4.),0.,true,3)
 check(fx.prints[0].style==3 and fx.prints[1].style==1,"Stone dust and soil hoofprints use different shapes")
 var bank=preload("res://render/arcana_art.gd").new()
 bank.crowns=[{summit={p=Vector2.ZERO}}]
 fx.footfall(Vector3(3.,bank.height(Vector2(3.,4.)),4.),.3,true,3,bank)
 var scuff=fx.prints.back()
 check(scuff.style==3 and scuff.pose.basis.y.y<.99,"Raised rock takes a tilted stone scuff instead of dirt")
 for i in fx.PRINT_LIMIT[3]+8: fx.footfall(Vector3.ZERO,0.,true,3)
 fx.render(world,[],.016,false,3)
 check(fx.prints_mesh.mesh.surface_get_array_len(0)==18,"The tread, heel puff and windblown dust use one footprint instance")
 var field=fx.tracks
 var was_visible=world.pasture.distant.visible
 world.pasture.distant.visible=true
 var at=world.pasture.position
 fx.footfall(at,0.,true,3)
 field.update(world,.1)
 var sample=Vector2i((Vector2(at.x,at.z)-field.origin)*(field.SIZE/field.SPAN))
 var toe=field.brushes[field.DIRECTIONS*field.LEVELS]
 var turned=field.brushes[(field.DIRECTIONS+2)*field.LEVELS]
 check(toe.get_pixel(3,5).a>toe.get_pixel(5,3).a and turned.get_pixel(3,5).a<turned.get_pixel(5,3).a,"Bent turf follows the direction of the hoof")
 check(field.field.get_pixelv(sample).r>.9,"A hoof presses the grass and soil in the same world cell")
 check(toe.get_pixel(4,3).a>.75 and toe.get_pixel(6,3).a==0.,"The disturbed margin extends beside the hoof and tapers to undisturbed grass")
 check(world.meadow.get_shader_parameter("track_map")==world.pasture.paint.get_shader_parameter("track_map"),"Ground and both grass distances share track data")
 check(fx.prints_mesh.visible_instance_count==fx.PRINT_LIMIT[3],"Hoofprints share a bounded draw even in a crowd")
 fx.render(world,[],2.5,false,3)
 check(fx.prints.size()==1 and fx.prints[0].style==1,"Hoof impressions outlast dusty scuffs on stone")
 fx.render(world,[],4.,false,3)
 check(fx.prints.size()==1,"Soft soil retains the impression past six seconds")
 check(field.active and field.field.get_pixelv(sample).r>.45,"Pressed grass stays down after dust disperses")
 fx.render(world,[],10.,false,3)
 check(fx.prints.is_empty(),"Impressions fade with the returning grass")
 for i in 201: fx.footfall(Vector3(i*.25,0.,3. if i%3 else 0.),0.,true,3)
 fx.update_prints(fx.PRINT_LIMIT[2],1.3)
 var packed=fx.slots.size()==fx.prints.size() and fx.slots.size()==48
 for e in fx.prints:
  if fx.slots[e.slot]!=e or e.pose.origin.x<32.25 or e.style!=1: packed=false
 check(packed,"Footprint slots stay packed after eviction, a quality change and stone dust expiry")
 fx.update_prints(0,.01)
 check(fx.slots.is_empty() and fx.print_clock==0. and fx.prints_mesh.visible_instance_count==0,"Low tier releases the entire footprint draw")
 field.stamps.clear()
 check(not field.active and not world.meadow.get_shader_parameter("show_tracks"),"Stale pressure clears after grass recovers")
 for i in 244: field.stamp(at,true)
 check(field.stamps.size()==field.MAX_STAMPS,"Long marches retain a bounded ground history")
 field.update(world,12.)
 world.pasture.distant.visible=was_visible
 var veil_order=world.veil.material_override.render_priority
 var glint_order=fx.sparks.mesh.surface_get_material(0).render_priority
 for tier in fx.variant.size():
  var order=fx.variant[tier].surface_get_material(0).render_priority
  check(veil_order<order and order<glint_order,"Burst draws above distant fog and below contact glints on tier %d"%tier)
 fx.scorch(world,p,3.,fx.Style.STORM)
 check(fx.scars.size()==1 and fx.scars[0].style==fx.Style.STORM,"Storm strikes leave an ionized impact mark")
 fx.scorch(world,p,5.,fx.Style.FIRE)
 check(fx.scars[0].pose.basis.x.length()<=2.75,"Wide fire spells keep displaced soil near the centre")
 fx.scorch(world,p,2.,fx.Style.FROST)
 check(fx.scars.size()==1 and fx.scars[0].style==fx.Style.FROST,"Overlapping spells replace the earlier mark")
 fx.scorch(world,Vector2(-1.4,-6.),3.,fx.Style.FIRE)
 check(fx.scars.size()==1,"No scorch decal floats over the river")
 fx.render(world,[],.2,false,3)
 check(fx.terrain_count==1 and fx.terrain_burns[0].w<0.,"Frost affects the actual terrain below the particles")
 check(fx.ground_marks.visible_instance_count==1,"Ground marks survive the first impact")
 fx.render(world,[],5.,false,3)
 check(fx.terrain_count==0,"Ground colour recovers when the mark expires")
 check(fx.ground_marks.visible_instance_count==0,"Ground marks fade out")
 fx.scorch(world,p,2.,fx.Style.FIRE)
 fx.render(world,[],.05,false,3)
 var ignition=fx.terrain_burns[0].z
 check(fx.bowls.x==0.,"No hole opens in the terrain during ignition")
 fx.render(world,[],.23,false,3)
 var shared=world.cover_materials.all(func(mat):
  return mat.get_shader_parameter("burn_count")==1 and mat.get_shader_parameter("track_map")==fx.tracks.map)
 check(world.cover_materials.size()==5 and shared,"Meadow, pasture, litter, tufts and ferns share impact and stride data")
 check(fx.bowls.x==1.,"Displaced soil exposes a recessed floor")
 var imprint=fx.scars[0]
 var middle=imprint.pose.origin
 fx.press_bank(imprint,[[middle+Vector3.RIGHT*7.,middle+Vector3.RIGHT*8.,1.]])
 check(not imprint.has("pressed"),"An unrelated fall cannot flatten a distant rim")
 fx.press_bank(imprint,[[middle-Vector3.RIGHT,middle+Vector3.RIGHT,.75]])
 var compression=imprint.tint
 fx.press_bank(imprint,[[middle-Vector3.BACK,middle+Vector3.BACK,.2]])
 check(compression==Color(.5,.5,.5,.75) and imprint.tint==compression,"The strongest resting contact stays imprinted in loose earth")
 check(ignition>fx.terrain_burns[0].z*4.,"The burnt area expands from first contact")
 fx.render(world,[],1.,false,3)
 fx.illuminate(3,Vector3.ZERO,0.,[])
 fx.ember_bounce(middle+Vector3.UP*28.)
 check(not fx.lights.back().visible,"Distant coals do not use a local light")
 fx.ember_bounce(middle+Vector3.UP*5.)
 check(fx.lights.back().visible and fx.lights.back().position.distance_to(middle)<.56,"Hot soil uses a spare light close to the ground")
 var shots=[Vector3.LEFT,Vector3.RIGHT,Vector3.BACK]
 fx.illuminate(3,Vector3.ZERO,0.,shots)
 fx.ember_bounce(middle)
 check(fx.lights.back().position==shots.back(),"Embers never steal a projectile slot")
 fx.render(world,[],3.72,false,3)
 fx.ember_bounce(middle)
 check(not fx.lights.back().visible,"Cold ash releases the light")
 check(fx.clods.visible_instance_count==1,"Displaced earth outlasts smoke")
 check(fx.terrain_heat.x==0. and fx.terrain_burns[0].w>.9,"Hot embers cool into a separate charred surface")
 fx.render(world,[],7.,false,3)
 check(fx.terrain_burns[0].w>.8 and fx.clods.visible_instance_count==1,"Cold char persists past twelve seconds")
 fx.render(world,[],12.1,false,3)
 check(fx.terrain_count==0 and fx.clods.visible_instance_count==0,"Old debris is reclaimed")
 fx.scorch(world,p,2.,fx.Style.FIRE)
 var debris=fx.clods.mesh.surface_get_arrays(0)
 const Earth=preload("res://render/ejecta.gd")
 var bank_start=Earth.CHUNKS*Earth.CLUMP_VERTICES
 check(fx.clods.mesh.get_surface_count()==1 and debris[Mesh.ARRAY_VERTEX].size()==bank_start+80*24+Earth.FLOOR_SECTORS*9,"All clods and broken sod share one surface")
 var inside=0
 var rigid=true
 var grounded=true
 for i in range(0,bank_start,Earth.CLUMP_VERTICES):
  var pivot=debris[Mesh.ARRAY_TEX_UV][i]
  var timing=debris[Mesh.ARRAY_TEX_UV2][i]
  if pivot.length()<.39: inside+=1
  # Every face must use the same nonzero flight axis and time of
  # landing. The resting plane passes through the clump's local origin.
  var clod_low=INF
  var clod_high=-INF
  for j in range(i,i+Earth.CLUMP_VERTICES):
   if pivot!=debris[Mesh.ARRAY_TEX_UV][j] or timing!=debris[Mesh.ARRAY_TEX_UV2][j]: rigid=false
   clod_low=minf(clod_low,debris[Mesh.ARRAY_VERTEX][j].y)
   clod_high=maxf(clod_high,debris[Mesh.ARRAY_VERTEX][j].y)
  if pivot.is_zero_approx() or timing.x<0. or timing.x>1.: rigid=false
  if clod_low>=0. or clod_high<=0.: grounded=false
 check(rigid,"Each tumbling clod has one flight axis and landing time")
 check(grounded,"Every clod has a buried base and a raised cap at rest")
 check(inside>0 and inside<Earth.CHUNKS/2,"A minority of displaced clumps fall back into the hollow")
 var patches=fx.ground_marks.mesh.surface_get_arrays(0)
 var aligned_shadows=true
 var patch_start=37*6
 for i in range(0,bank_start,Earth.CLUMP_VERTICES):
  var pivot=debris[Mesh.ARRAY_TEX_UV][i]
  if pivot.length()<.39: continue
  for j in range(patch_start,patch_start+6):
   var mark=patches[Mesh.ARRAY_VERTEX][j]
   var flight=patches[Mesh.ARRAY_TEX_UV2][j]-Vector2(37.,0.)
   if mark.y<=0. or Vector2(mark.x,mark.z).distance_to(pivot)>.0001: aligned_shadows=false
   if flight.distance_to(debris[Mesh.ARRAY_TEX_UV2][i])>.00001: aligned_shadows=false
  patch_start+=6
 check(aligned_shadows and patches[Mesh.ARRAY_VERTEX].size()==patch_start,"Every outer chip shares its landing point and time with one contact patch")
 check(fx.ground_marks.mesh.get_surface_count()==1,"Settled fragments share the existing smoke and ember draw")
 var rim=AABB()
 for i in range(bank_start,debris[Mesh.ARRAY_VERTEX].size()):
  rim=rim.expand(debris[Mesh.ARRAY_VERTEX][i])
 var closed=true
 for i in 80:
  var base=bank_start+i*24
  var next=bank_start+((i+1)%80)*24
  for row in 4:
   if debris[Mesh.ARRAY_VERTEX][base+row*6+2]!=debris[Mesh.ARRAY_VERTEX][next+row*6+1]: closed=false
 check(closed,"Raised soil joins at every seam, including the wrap")
 check(rim.position.y<-.04 and rim.end.y>.1,"Broken soil rises above grade and tapers below ground")
 check(world.pasture.paint.get_shader_parameter("burns")==fx.terrain_burns,"Grass follows soil damage")
 fx.scars[0].time=.7
 fx.shade_terrain(world)
 check(fx.bowls.x==0. and fx.terrain_burns[0].w>0.,"Recovering grass grows over solid scorched ground")
 fx.scorch(world,p,2.,fx.Style.FROST)
 fx.render(world,[],.1,false,3)
 check(not fx.scars[0].has("pressed"),"A replacement mark releases the old landing imprint")
 check(fx.bowls==Vector4.ZERO,"Frost restores the ground under a previous fire")
 check(fx.clods.visible_instance_count==0,"Replacement frost releases displaced earth")
 fx.render(world,[],5.,false,3)
 check(world.pasture.paint.get_shader_parameter("burn_count")==0,"Grass recovers after the last mark")

func check_particles(world,m):
 var fx=world.impacts
 var p=m.u[1].p
 fx.render(world,[],0.,true,3)
 fx.render(world,[[p,p,Color.ORANGE,5.]],.05,false,3)
 fx.illuminate(3,Vector3.ZERO,0.,[],false)
 var close_energy=fx.lights[0].light_energy
 var close_y=fx.lights[0].position.y
 fx.illuminate(3,Vector3.ZERO,0.,[],true)
 check(fx.lights[0].light_energy>close_energy and fx.lights[0].position.y>close_y,"Command firelight clears the crowd without increasing the close flash")
 fx.illuminate(3,Vector3.ZERO,0.,[],false)
 check(is_equal_approx(fx.lights[0].light_energy,close_energy),"Switching to perspective restores the close flash")
 var tint=[Color.GOLD,m.Dragon.FIRE,Color("7cdaff"),Color.AQUAMARINE,Color("d7a0ff")]
 var events=[]
 for c in tint: events.append([p,p,c,2.])
 events.append([m.Dragon.DEN,p,m.Dragon.FIRE,0.])
 events.append([p,p+Vector2.RIGHT,Color.CYAN,0.])
 events.append([p,Vector2(800,800),Color.ORANGE,3.])
 fx.render(world,[],0.,true,3)
 fx.render(world,events,.016,false,3)
 check(world.daylight.mesh.material.get_shader_parameter("glow").w>0.,"Local light scatters through the valley air")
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
 check(world.daylight.mesh.material.get_shader_parameter("glow")==Vector4.ZERO and fx.scars.is_empty(),"Low detail releases scattering and terrain marks")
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
  check(model.paint.get_shader_parameter("sidearm")==(slot==model.FPS.Gear.PISTOL),
   "Scene lighting follows the visible pistol across swaps "+str(slot))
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
  if slot==model.FPS.Gear.PISTOL:
   var finishes={}
   for uv in carried[Mesh.ARRAY_TEX_UV]: finishes[roundi(uv.x)]=true
   for dye in [model.WALNUT,model.STEEL,model.SILVER,model.JADE]:
    check(finishes.has(model.FINISH[dye]),"Swift pistol shares surface "+dye+" with other views")
   check(not finishes.has(model.FINISH[model.LEATHER]),"Pistol world model excludes the first-person glove")
   var muzzle=model.carried[slot].get_aabb().position.z
   check(absf(muzzle-model.TIPS[slot])<.01,"Pistol flash remains aligned with the visible nose")
   check(data[Mesh.ARRAY_VERTEX].size()<10000,"Pistol camera assembly stays below ten thousand vertices")
  if slot in [0,2]:
   check(prop.get_child_count()==1,"Camera contains the imported body "+str(slot))
   if not prop.get_child_count(): continue
   var body=prop.get_child(0)
   check(no_flash and body.mesh==model.carried[slot] and carried[Mesh.ARRAY_TANGENT]!=null,"Textured rig and camera share only the body "+str(slot))
   check(body.material_override.get_shader_parameter("camera_item")==true,"Camera body uses near depth "+str(slot))
   for key in ["pigment","relief","alloy"]:
    check(body.material_override.get_shader_parameter(key) is Texture2D,"Camera binds "+key+" "+str(slot))
  else:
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
