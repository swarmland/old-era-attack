extends Node3D
signal effects_ready(events,visibility)
signal footstep(hero)
var troop_steps=PackedVector2Array()
var hoof_steps=PackedVector2Array()
const Architecture=preload("res://architecture.gd")
const Landscape=preload("res://landscape.gd")
const Isles=preload("res://archipelago.gd")
const ShipModel=preload("res://ship_model.gd")
const Veyra=preload("res://veyra.gd")
const Roster=preload("res://roster.gd")
const Spruce=preload("res://spruce.gd")
const Surfaces=preload("res://surface_maps.gd")
const Gait=preload("res://gait.gd")
const COLORS = [Color("156981"),Color("982e31"),Color("794890")]
var kit = {}
var following=true
var eagle=false
var supplies=preload("res://supply_art.gd").new()
var preview_race=-1
const FIGHTERS=["warrior","sun_knight","stonewarden","reaver"]
const MAGES=["wizard","archon","geomancer","stormbinder"]
var spell_preview={}
var arcana=preload("res://arcana_art.gd").new()
var forest_art=preload("res://forest_art.gd").new()
var inspect_aura=false
var wall_ghosts=[]
var champion
var character_maps=preload("res://character_maps.gd").new()
var champion_scenes={}
var champion_materials={}
var regalia={}
var lion_texture:Texture2D
var preview_actor
var studio=OmniLight3D.new()
var plinth_grain:Texture2D
var featured=""
const REALMS=["shooter","king","palace","soldier","archer","cavalry","villager","scout","tower","armory","academy","stable","siege"]
const PALETTES=[
 {},
 {"e5cc9f":"cfddad","c3afa0":"a6b88b","d2c2ac":"c6d7ab","dfcbb2":"dce4bd","ffb733":"94f4ac","bc743a":"418960","30344b":"253e38","46526a":"426a55","8ea5b6":"96c795"},
 {"e5cc9f":"887672","c3afa0":"645661","d2c2ac":"7b6b6c","dfcbb2":"94807a","ffb733":"ff903d",
  "bc743a":"b6542c","fff0c6":"dda366","30344b":"382c39","46526a":"604451","8ea5b6":"ce834d"},
 {"ffb733":"c478fc","bc743a":"824589","46526a":"473253","8ea5b6":"a7ba86","1e2a40":"282036"}]

var shade = PlaneMesh.new()
var skirts={}

func foundation_skirt(node,kind):
 var working=kind=="foundation"
 var fit=Architecture.scaffold_fit(node.mesh.get_aabb()) if working else Vector4.ZERO
 if not skirts.has(fit):
  var half=Vector2(2.,1.6)
  var patch=PlaneMesh.new()
  patch.size=half*2.+Vector2.ONE*(5.6 if working else 4.6)
  var paint=ShaderMaterial.new()
  paint.shader=preload("res://foundation_skirt.gdshader")
  paint.set_shader_parameter("half_span",half)
  paint.set_shader_parameter("working",working)
  paint.set_shader_parameter("scaffold",fit)
  paint.set_shader_parameter("noise_map",plinth_grain)
  Surfaces.bind(paint,"soil","res://art/surfaces/"+Surfaces.MAPS.soil+"_diff_1k.jpg")
  Surfaces.bind(paint,"soil_nor_gl","res://art/surfaces/"+Surfaces.MAPS.soil+"_nor_gl_1k.jpg")
  paint.render_priority=-4
  patch.material=paint
  skirts[fit]=patch
 var pad=mesh_node(skirts[fit],Vector3.UP*.023,node)
 pad.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 pad.visibility_range_end=85.

var models = {}
var departures=[]
var last_match=0
# Rebuilt with the rendered frame, including instanced troops. The minimap
# still uses team sight independently of the current camera.
var label_units=[]
var fog_stamps={}
var damage=preload("res://damage_motion.gd").new()
var view_model = preload("res://arc.gd").new()
var cam = Camera3D.new()
var sun:DirectionalLight3D
var leaves:MultiMeshInstance3D
var water_sites=PackedVector2Array()
var ranges=[]
var low_ranges=[]
var ocean:ShaderMaterial
var range_map
var daylight:MeshInstance3D
var grasses=Node3D.new()
var pasture=preload("res://pasture.gd").new()
var ground_cover=[]
var blade_material:ShaderMaterial
var overhead_cover=false
var foliage_materials=[]
var fog = Image.create(int(Isles.EXTENT.x),int(Isles.EXTENT.y),false,Image.FORMAT_RGBA8)
var fog_texture=ImageTexture.create_from_image(fog)
var veil
var fog_time = 0.
var formation=preload("res://formation.gd").new()
var impacts=preload("res://impacts.gd").new()
var detail=3
var tower_art=preload("res://tower_art.gd").new()
var cart_flash=StandardMaterial3D.new()
var flash=ShaderMaterial.new()

var litter=[]
var ground
var meadow
var cover_materials=[]
var low_meadow
var extras=Node3D.new()
var requested=3
var slow_time=0.
var stable_time=0.
var recovery_goal=4.
var restored_for=0.
var reduced=false
var wide=false

func quality(level):
 requested=level
 restored_for=0.
 recovery_goal=4.
 reduced=false
 slow_time=0.
 stable_time=0.
 var low=level==0
 Surfaces.quality(low)
 arcana.refresh_peaks(self)
 character_maps.quality(low)
 # Brood instances have private animation parameters and share one plate map.
 for node in models.values():
  if node is Veyra: node.skin.set_shader_parameter("carapace",scales.get_shader_parameter("carapace"))
 for leaves_material in foliage_materials: leaves_material.set_shader_parameter("simple_mask",low)
 sun.shadow_enabled=not low
 leaves.visible=level>=2 and not wide
 daylight.visible=not low
 extras.visible=not low
 ground.material_override=low_meadow if low else meadow
 for patch in low_ranges: patch.visible=low
 for patch in ranges: patch.visible=not low
 apply_budget(level)

func apply_budget(level):
 detail=level
 view_model.set_detail(level)
 ocean.set_shader_parameter("chop",level>=2)
 var post=daylight.mesh.material
 post.set_shader_parameter("terrain_rays",level>=3)
 post.set_shader_parameter("samples",mini(5,[0,4,8,12][level]) if wide else [0,4,8,12][level])
 post.set_shader_parameter("ray_steps",[0,9,17,26][level])
 sun.directional_shadow_max_distance=[0.,40.,59.,82.][level]
 # The command camera views a shallow slice around 49 m from the eye.
 # Fit one continuous shadow map around it instead of splitting at 38%.
 sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL if overhead_cover or level<=1 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
 if overhead_cover and level>0: sun.directional_shadow_max_distance=96. if wide else 68.
 sun.shadow_bias=.018 if overhead_cover else .025
 sun.shadow_normal_bias=.45 if overhead_cover else .68
 grasses.visible=level>=2 and not wide
 leaves.visible=level>=2 and not wide
 cover_budget()

func cover_budget():
 # Orthographic cameras sit high above the ground even when zoomed in.
 # Use the frustum there. Perspective blades fade before cell culling.
 var reach=[24.,40.,54.,70.][detail]
 blade_material.set_shader_parameter("fade_end",reach)
 for patch in ground_cover:
  patch.visible=not wide
  patch.visibility_range_end=0. if overhead_cover else reach+18.

func adapt(dt):
 # Hysteresis avoids switching every frame near the budget. Only change
 # visual detail, never simulation frequency, fog logic or threat markers.
 if requested<2 or dt<=0.: return
 dt=minf(.1,dt)
 slow_time=clampf(slow_time+(dt if dt>.025 else -dt*.7),0.,1.)
 if reduced:
  # A single late simulation tick should not lock the renderer in Balanced.
  # Require three seconds of fast frames for each second over budget.
  stable_time=maxf(0.,stable_time+(dt if dt<.020 else -3.*dt))
  if stable_time>=recovery_goal:
   reduced=false
   slow_time=0.
   restored_for=0.
   apply_budget(requested)
 elif slow_time>.56:
  # Back off if the higher preset proved unsustainable on this device.
  if restored_for>0. and restored_for<12.: recovery_goal=minf(32.,recovery_goal*2.)
  reduced=true
  stable_time=0.
  apply_budget(1)
 elif stable_time>0.:
  restored_for+=dt
  if restored_for>=12.:
   recovery_goal=4.
   stable_time=0.
   restored_for=0.

func mat(c):
 var m = StandardMaterial3D.new()
 m.albedo_color=c
 return m

func mesh_node(mesh,position_3d,parent=self):
 var node = MeshInstance3D.new()
 node.mesh=mesh
 parent.add_child(node)
 node.position=position_3d
 return node

func block(p,s,c):
 var b = BoxMesh.new()
 b.size=s
 b.material=mat(c)
 return mesh_node(b,p)

func pos(p,h=0.):
 return Vector3(p.x,h+arcana.height(p),p.y)

func guardian_crystals(node,tint):
 var orbit=Node3D.new()
 orbit.name="Orbit"
 node.add_child(orbit)
 var crystal=SphereMesh.new()
 crystal.radial_segments=5
 crystal.rings=1
 crystal.radius=.105
 crystal.height=.48
 var gem=ShaderMaterial.new()
 gem.shader=preload("res://guardian_shard.gdshader")
 gem.set_shader_parameter("hue",tint)
 crystal.material=gem
 for j in 5:
  var angle=TAU*j/5.
  var shard=mesh_node(crystal,Vector3(cos(angle),0,sin(angle)),orbit)
  shard.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  shard.rotation=Vector3(.38,-angle,0.)

# Average adjacent faces at curved edges, keeping sharp corners and caps crisp.
func smooth_edges(faces,normals,threshold):
 var adjacent={}
 var indices=PackedInt32Array()
 for tri in faces:
  for corner in [1,3,2]:
   var idx=int(tri[corner])
   if not adjacent.has(idx): adjacent[idx]=[]
   adjacent[idx].append(normals[indices.size()])
   indices.append(idx)
 for i in indices.size():
  var n=normals[i]
  var total=Vector3.ZERO
  for other in adjacent[indices[i]]:
   if n.dot(other)>threshold: total+=other
  if total.length_squared()>.001: normals[i]=total.normalized()

# Store surface type in unused vertex alpha before applying faction palettes.
# Negative UV2.y selects a wardrobe swatch or a face atlas quadrant.
# Four rows of the court atlas. Keep fallback pigments for distant formations.
const COURT=["154251","f3ddb4","504541","503a32","354325","1f324f","784933","273f59",
 "772530","e0d4bc","235562","364863","787573","cc9756","70432e","585558"]
const CRESTS={"warrior":0,"sun_knight":1,"stonewarden":2,"reaver":3,
 "wizard":4,"archon":5,"geomancer":6,"stormbinder":7,"king":8,"shooter":11,"tidecaller":7}
const WARDROBE={
 "757471":-1., "team":-2., "741f29":-2., "623a31":-3., "845035":-3.,
 "75818a":-4., "46526a":-4., "8ea5b6":-4., "576473":-4., "bc743a":-4., "ffb733":-4.,
 "bd8462":-5., "cf996f":-6., "a26b4d":-7., "79814f":-8.
}

func surface_type(k,key):
 if key in ["757471","75818a"]: return .8
 if (k in FIGHTERS or k in ["king","archer","scout","shooter"]) and WARDROBE.get(key,0.)<=-5.:
  return .961
 if (k in ["king","tidecaller"] or k in MAGES or k in FIGHTERS) and key in ["452a21","d3bda4","274140","161418","f8eccd"]: return .77
 if k in ["king","villager","tidecaller","archer","scout"] or k in MAGES or k in FIGHTERS:
  if key in ["bd8462","cf996f","a26b4d","79814f"]: return .97
  if key in ["948776","a18a54","713c24","393133","755242","c6a968","5c3724"]: return .84
 if (k in MAGES or k=="tidecaller") and key in ["a8fff5","ceff8b","ffd77e","f4aaff"]: return .73
 if k=="shooter" and key in ["77ffdf","5fded6"]: return .73
 if k in ["cavalry","scout"] and key in ["714132","49332d","2d2525"]: return .84
 if k.begins_with("scaffold") and key not in ["353534","a99385"]: return .6
 if k=="wall": return 0.
 if (k=="tower" and key in ["fff0c6","46526a"]) or (k=="palace" and key=="fff0c6"): return .4
 if k=="farm":
  if key=="bd6134": return .66
  if key=="79462a": return .03
  if key=="326c74": return .1
 if k=="hoard" and key in ["be691b","ffdd67","de8c1c","ffbc38"]: return .2
 if k=="dragon": return Veyra.SURFACES.get(key,1.)
 if key in ["534f4a","68524a","824a36","304654","3b5261","425866","344959","3c5463"] or Architecture.ROOFS.values().has(key): return .66
 # Reserve separate stone finishes for wall caps and bridge paving.
 if k in ["curtain","bridge"]:
  var trim="fff0c6" if k=="curtain" else "c3afa0"
  if key==trim or key in ["a99385","ab9689","d2c2ac","e5cc9f"]:
   return .415 if k=="curtain" else .45
 if key in ["ffbb56","ffea85"]: return .925 if k in Architecture.BUILDINGS else .94
 if key=="ffe965": return .9
 if key in ["ffb733","bc743a","ffe6a4","ffda54","ed9429"]: return .2
 if k=="golem": return .045
 # Tag only the spring rim for the damp stone finish.
 if k=="water" and key!="39d5de":
  return .063 if key in ["746d61","67665a","576152"] else 0.
 if k in ["crags","mountain","gold"]: return 0.
 if key=="39d5de": return .114
 if key=="623a31" and k!="bridge": return 1.
 if key in ["e5cc9f","a99385","d2c2ac","dfcbb2","c3afa0","ab9689"]:
  return .38 if key=="e5cc9f" and k in Architecture.HALLS else .4
 if key in ["864734","623a31","544038"]: return .6
 if key in ["353534","46526a","8ea5b6","30344b","576473"]: return .8
 return 1.

# Pairs of triangles join successive cross-sections of limbs and
# roots. Average the rails around each ring to remove its taper
# from the grain direction. Negative U distinguishes wood from leaves.
static func bark_axes(points,faces):
 var axes={}
 for i in range(faces.size()-1):
  var a=faces[i]
  if a[4]!=0: continue
  var b=faces[i+1]
  var span=int(a[2]-a[1])
  # The continuous trunk uses one vertical projection across all
  # rings. Only the smaller, independent limb segments need an axis.
  if span not in [4,6] or b[4]!=0 or a[1]!=b[1] or a[3]!=b[2] or a[3]-b[3]!=span: continue
  var origin=int(a[1])
  if axes.has(origin): continue
  if origin+span*2>points.size(): continue
  var axis=Vector3.ZERO
  for j in span: axis+=points[origin+j+span]-points[origin+j]
  axis=axis.normalized()
  if axis.y<0.: axis=-axis
  var grain=Vector2(-3.+axis.x,axis.z-1.)
  for j in span: axes[origin+j]=grain
 return axes

# Split a broadleaf spray into a leading shoot and a shorter lateral
# shoot, both attached to the same twig. Keep the distant meshes small.
func fork_leaves(points,faces):
 var extra=[]
 for tri in faces:
  if tri[4]!=4 or tri[5]!=0 or tri[6]!=1 or tri[7]!=2: continue
  var base=int(tri[1])
  var root=(points[base]+points[base+1])*.5
  var tip=(points[base+2]+points[base+3])*.5
  var wing=(points[base+3]-points[base+2])*.5
  var axis=(tip-root).normalized()
  var seed=sin(base*2.39996)
  var side=1. if seed>0. else -1.
  var spread=wing.rotated(axis,.61*seed)*.84
  # Lift sunward shoots and let longer lateral branches droop.
  # Twist the tips independently to break the flat card silhouette.
  var lift=sin(base*.711)
  # Keep the leading shoot proportional to its supporting twig.
  # A fixed extension made the shortest sprays into narrow spikes.
  var lead=root+(tip-root)*(.94+.16*lift)-wing*side*.48
  lead.y+=.19*lift+.035
  # Align each pair of edges across its own stem. A lateral shoot can
  # turn almost parallel to the old wing, collapsing its leaves to a line.
  # Keep the silhouette irregular without paying for broad overlapping
  # sheets throughout the crown. Shorten the stem with the leaf span.
  # A heavy lateral hangs below the twig. Short upright leaders fill
  # the spaces between the larger fans without another layer of cards.
  var exposure=smoothstep(2.6,5.8,root.y)
  var outward=Vector3(root.x,0.,root.z).normalized()
  var droop=(.5+.5*sin(base*.376))*(1.-.73*exposure)
  lead+=outward*(.055+.105*droop)-Vector3.UP*(.23*droop)
  var size=.86+.14*sin(base*1.317)
  lead=root.lerp(lead,size)
  spread*=size*.94
  var stem=root.direction_to(lead)
  # Bound the span against the new stem after bending. A downward
  # turn can shorten a shoot almost to its own width.
  # Long stems would stretch the scanned leaves into thin ribbons.
  # Let the terminal shoots spread apart instead of stretching the tips.
  lead=root+(lead-root).limit_length(.79)
  var length=root.distance_to(lead)
  spread=spread.slide(stem).normalized()*clampf(spread.length(),.34*length,.66*length)
  var fan=spread.rotated(stem,.32*lift)
  points[base]=root+spread*.69
  points[base+1]=root-spread*.69
  points[base+2]=lead-fan
  points[base+3]=lead+fan
  var origin=points.size()
  var across=wing.rotated(axis,side*(.87+.48*absf(seed)))*.77
  var end=root+(tip-root)*(.62+.22*cos(base*.76))+wing*side*1.09
  end.y-=.08+.19*seed+.12*lift
  end+=outward*(.11+.17*droop)-Vector3.UP*(.27*droop)
  size=.86+.14*cos(base*1.167)
  end=root.lerp(end,size)
  across*=size
  stem=root.direction_to(end)
  end=root+(end-root).limit_length(.68)
  length=root.distance_to(end)
  across=across.slide(stem).normalized()*clampf(across.length(),.34*length,.66*length)
  points.append(root+across*.63)
  points.append(root-across*.63)
  across=across.rotated(stem,-.29*seed)
  points.append(end-across)
  points.append(end+across)
  extra.append([tri[0],origin,origin+1,origin+2,4,0,1,2])
  extra.append([tri[0],origin,origin+2,origin+3,4,0,2,3])
 faces.append_array(extra)

# All palettes share geometry. Split the body and leg pivots and calculate
# face normals once per Blender model, then only recolor each variant.
func build_meshes(k,data,material):
 if k=="bridge": Architecture.wear_bridge(data)
 if k in Architecture.BUILDINGS:
  data=Architecture.new().finish(k,data)
 # Keep the same runtime key for both palette-only and sculpted lineages.
 var first_variant=0
 if k.ends_with("_elf") or k.ends_with("_dwarf"):
  first_variant=2 if k.ends_with("_elf") else 4
  k=k.get_slice("_",0)
 var points=PackedVector3Array()
 for v in data[0]: points.append(Vector3(v[0],v[1],v[2]))
 # Open the silhouette by varying the length and spread of each spray.
 # The two lower corners stay fixed to the twig. Every triangle that
 # shares a tip gets exactly the same position before normal generation.
 if k in ["tree","maple","grove","autumn","coppice","copper"]:
  for tri in data[1]:
   if tri[4]!=4 or tri[5]!=0 or tri[6]!=1 or tri[7]!=2: continue
   var base=int(tri[1])
   var root=(points[base]+points[base+1])*.5
   var tip=(points[base+2]+points[base+3])*.5
   var wing=(points[base+3]-points[base+2])*.5
   var seed=sin(base*2.39996)
   var growth=.88+.32*seed
   var bough=(tip-root)*growth
   var spread=.72+.17*cos(base*1.543)
   var reach=Vector3(root.x,0.,root.z).normalized()
   tip=root+bough+reach*(.067+.159*seed)-Vector3.UP*.096*growth*growth
   points[base+2]=tip-wing*spread
   points[base+3]=tip+wing*spread
 var source_faces=data[1]
 var hardwood=k in ["tree","maple","coppice","copper"]
 if hardwood:
  source_faces=source_faces.duplicate()
  fork_leaves(points,source_faces)
 var parts={}
 for tri in source_faces:
  # Replace the decorative spire above the watch platform with an open parapet.
  if k=="tower":
   var lip=preload("res://garrison.gd").DECK-.101
   if points[int(tri[1])].y>=lip and points[int(tri[2])].y>=lip and points[int(tri[3])].y>=lip: continue
  var part=0 if int(tri[4]) in [3,4] else int(tri[4])
  if not parts.has(part): parts[part]=[]
  parts[part].append(tri)
 var neutral=k.begins_with("scaffold") or k in ["tree","maple","peak","mountain","gold","water","wall",
  "bridge","grove","autumn","coppice","copper","cottage","guildhall","curtain","belfry","dragon","crags","hoard","grain","wheat"]
 var variants=6 if k in REALMS else (2 if k in FIGHTERS or (k in MAGES and k!="archon") else 3)
 if k in ["king","shooter"]: variants=2
 if k in ["warden","tidecaller"]:
  variants=1
  first_variant=2
 if neutral: variants=1
 var playable=k in FIGHTERS or k in MAGES or k in ["king","shooter","tidecaller"]
 var dressed=playable or k in ["guard","warden","villager","soldier","archer","scout","cavalry"]
 var fabrics=WARDROBE.duplicate()
 if dressed:
  for i in COURT.size(): fabrics[COURT[i]]=-10.-i
  fabrics["623a31"]=-24.
  fabrics["75818a"]=-22.
  fabrics["46526a"]=-22.
  if k=="warden": fabrics["46526a"]=-23.
  if k=="shooter": fabrics["30404a"]=-13.
  if k=="warden": fabrics["787573"]=-23.
  if k=="tidecaller": fabrics["team"]=-20.
 for part in parts:
  var verts=PackedVector3Array()
  var normals=PackedVector3Array()
  var faces=parts[part]
  for tri in faces:
   var a=points[int(tri[1])]
   var b=points[int(tri[2])]
   var c=points[int(tri[3])]
   var normal=(b-a).cross(c-a).normalized()
   verts.append(a)
   verts.append(c)
   verts.append(b)
   for j in 3: normals.append(normal)
  var tree=k in ["tree","maple","grove","autumn","coppice","copper","treant"]
  if k=="mountain": smooth_edges(faces,normals,.86)
  elif k!="peak": smooth_edges(faces,normals,.18 if tree or (part==8 and playable) else .61)
  var arrays=[]
  arrays.resize(Mesh.ARRAY_MAX)
  arrays[Mesh.ARRAY_VERTEX]=verts
  arrays[Mesh.ARRAY_NORMAL]=normals
  # UV2 holds local occlusion and the crop wind mask. Preserve UV for cloth.
  if data.size()>2 or k=="wheat" or dressed:
   var environment=PackedVector2Array()
   for tri in faces:
    var channel=fabrics.get(tri[0],0.) if dressed else float(k=="wheat")
    if tri[4]==3 and CRESTS.has(k) and tri[0] in ["team","30404a"]:
     channel=-10.-CRESTS[k]
    for corner in [1,3,2]:
     var shadow=data[2][int(tri[corner])]/255. if data.size()>2 else 0.
     if k=="dragon":
      # +1 torso, 0 wings, -1 skull, -2 jaw, -3 flexible mouth corners.
      channel=1. if part==0 else (-1. if part==8 else (-2. if part==9 else 0.))
      if tri[0]==Veyra.CORNER: channel=-3.
     environment.append(Vector2(shadow,channel))
   arrays[Mesh.ARRAY_TEX_UV2]=environment
  var flags=0
  if k=="dragon" and abs(part)==7:
   # Upload the sculpted rest pose once. Keep the flight coordinates
   # in VERTEX for skin mapping and share the buffers with the brood.
   var folded=PackedVector3Array()
   var resting_normals=PackedVector3Array()
   for tri in faces:
    for corner in [1,3,2]:
     var point=data[4][int(tri[corner])-int(data[3])]
     folded.append(Vector3(point[0],point[1],point[2]))
    var index=folded.size()-3
    var edge=folded[index+2]-folded[index]
    var normal=edge.cross(folded[index+1]-folded[index]).normalized()
    for j in 3: resting_normals.append(normal)
   smooth_edges(faces,resting_normals,.61)
   arrays[Mesh.ARRAY_CUSTOM0]=folded.to_byte_array().to_float32_array()
   arrays[Mesh.ARRAY_CUSTOM1]=resting_normals.to_byte_array().to_float32_array()
   flags=(Mesh.ARRAY_CUSTOM_RGB_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)|(Mesh.ARRAY_CUSTOM_RGB_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
  if tree:
   # The same material draws ivy and living guardians. Only woodland
   # trees should inherit the asymmetry of the trunk and its branches.
   if k!="treant":
    var canopy_mask=PackedVector2Array()
    canopy_mask.resize(verts.size())
    canopy_mask.fill(Vector2.DOWN)
    arrays[Mesh.ARRAY_TEX_UV2]=canopy_mask
   var grain=bark_axes(points,faces) if k!="treant" else {}
   var tex=PackedVector2Array()
   var corners=[Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]
   for tri in faces:
    for j in [5,7,6]:
     if tri[4]==4:
      var pt=verts[tex.size()]
      normals[tex.size()]=Vector3(pt.x*.52,.65+(pt.y-4.)*.29,pt.z*.52).normalized()
      tex.append(corners[int(tri[j])])
     else: tex.append(grain.get(int(tri[1]),Vector2(-1,-1)))
   arrays[Mesh.ARRAY_NORMAL]=normals
   arrays[Mesh.ARRAY_TEX_UV]=tex
  if k in Architecture.HALLS or k=="palace" or k.begins_with("scaffold"):
   var banner_uv=PackedVector2Array()
   for tri in faces:
    # Reserve -1 for wall pennants. Roof cloth already carries its
    # own wind coordinates below -1.5. Both go up after construction.
    var hanging=k in Architecture.HALLS and tri[0] in ["team","ffb733","bc743a"]
    for j in [1,3,2]:
     var point=data[0][int(tri[j])]
     banner_uv.append(point[3] if point.size()==4 else (Vector2.LEFT if hanging else Vector2.ZERO))
   arrays[Mesh.ARRAY_TEX_UV]=banner_uv
  if part==0 and parts.has(2):
   var cloth=PackedVector2Array()
   for tri in faces:
    var mark=Vector2.RIGHT if tri[4]==3 else Vector2.ZERO
    if playable and mark==Vector2.ZERO:
     for j in 3:
      var height=verts[cloth.size()].y
      cloth.append(Vector2(0.,1.-smoothstep(.18,.96,height)))
    else:
     for j in 3: cloth.append(mark)
   arrays[Mesh.ARRAY_TEX_UV]=cloth
  for variant in range(first_variant,first_variant+variants):
   var team=variant%2 if k in REALMS else variant
   var race=int(variant/2) if k in REALMS else 0
   if k in FIGHTERS: race=FIGHTERS.find(k)
   if k in MAGES: race=MAGES.find(k)
   var palette={"team":COLORS[team]}
   if k=="tidecaller": palette.team=Color("228991")
   if k=="warden": palette.team=Color("184655")
   var colors=PackedColorArray()
   for tri in faces:
    var key=tri[0]
    if not palette.has(key):
     var pigment=Color(PALETTES[race].get(key,key))
     if key in ["304654","3b5261","425866","344959","3c5463"]:
      pigment=pigment.lerp(COLORS[team],.14)
     pigment.a=surface_type(k,key)
     palette[key]=pigment
    var tint:Color=palette[key]*(.96+.04*normals[colors.size()].y)
    tint.a=palette[key].a
    colors.append(tint)
    colors.append(tint)
    colors.append(tint)
   arrays[Mesh.ARRAY_COLOR]=colors
   var mesh=ArrayMesh.new()
   mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},flags)
   if flags==0 and (hardwood or k=="dragon" or playable or k in Architecture.BUILDINGS or k.begins_with("scaffold")):
    # Reuse matching corners within each joint without welding UV seams,
    # material changes, rig boundaries or hard edges.
    var indexed=SurfaceTool.new()
    indexed.create_from(mesh,0)
    indexed.index()
    indexed.optimize_indices_for_cache()
    mesh=indexed.commit()
   mesh.surface_set_material(0,material)
   kit[k+str(variant)+("" if part==0 else str(part))]=mesh
 if neutral:
  kit[k+"1"]=kit[k+"0"]
  kit[k+"2"]=kit[k+"0"]

var scales=ShaderMaterial.new()
var dragon_mouth=Vector3.ZERO
var hoard:MeshInstance3D
func _ready():
 var paint = mat(Color.WHITE)
 paint.vertex_color_use_as_albedo=true
 paint.cull_mode=BaseMaterial3D.CULL_DISABLED
 cart_flash.albedo_color=Color("ff975529")
 cart_flash.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 cart_flash.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
 cart_flash.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 flash.shader=preload("res://hit_light.gdshader")
 var canopy=ShaderMaterial.new()
 canopy.shader=preload("res://canopy.gdshader")
 Surfaces.bind(canopy,"spray","res://art/surfaces/broadleaf.png")
 var enamel=ShaderMaterial.new()
 enamel.shader=preload("res://enamel.gdshader")
 var landscape=Landscape.new()
 for shader in [canopy,enamel]: shader.set_shader_parameter("noise_map",landscape.noise_map)
 scales.shader=preload("res://wyrm.gdshader")
 scales.set_shader_parameter("noise_map",landscape.noise_map)
 Surfaces.bind(scales,"carapace","res://art/surfaces/carapace.png")
 scales.set_shader_parameter("scutes",Surfaces.read("res://art/surfaces/wyrm_scales.png"))
 enamel.set_shader_parameter("vault",landscape.vault)
 enamel.set_shader_parameter("skyline",landscape.skyline)
 Surfaces.bind(enamel,"wardrobe","res://art/wardrobe/materials.png")
 Surfaces.bind(enamel,"veterans","res://art/wardrobe/veterans.png")
 Surfaces.bind(enamel,"court","res://art/wardrobe/court.png")
 Surfaces.bind(enamel,"portraits","res://art/wardrobe/faces.png")
 Surfaces.bind_maps(enamel,["cliff","planks"])
 Surfaces.bind(enamel,"blocks_diff","res://art/surfaces/ashlar.png")
 Surfaces.bind(enamel,"blocks_nor_gl","res://art/surfaces/limestone.png")
 Surfaces.bind_maps(canopy,["bark"])
 var fir=canopy.duplicate()
 Surfaces.bind_maps(fir,["bark"])
 Surfaces.bind(fir,"spray","res://art/surfaces/needles.png")
 foliage_materials=[canopy,fir]
 kit["young_fir"]=Spruce.new().grow(fir,132,true)
 for i in 3: kit["spruce"+str(i)]=Spruce.new().grow(fir,132+i*475)
 preload("res://kit_cache.gd").build(self,[enamel,canopy,scales,paint])
 var stone=landscape.material("outcrop")
 Surfaces.bind_maps(stone,["cliff"])
 kit.mountain0.surface_set_material(0,stone)
 formation.prepare_contacts(self)
 for k in formation.TROOPS: formation.prepare(self,k)
 add_child(cam)
 cam.current=true
 cam.add_child(studio)
 studio.position=Vector3(1.7,.86,-2.65)
 studio.omni_range=3.6
 studio.light_color=Color("ffe2bf")
 studio.light_energy=1.3
 studio.visible=false
 cam.add_child(view_model)
 view_model.paint.set_shader_parameter("vault",landscape.vault)
 view_model.paint.set_shader_parameter("skyline",landscape.skyline)
 Surfaces.bind(view_model.paint,"tooling","res://art/surfaces/chased.png")
 Surfaces.bind(view_model.paint,"scroll","res://art/surfaces/scroll.png")
 view_model.rotation.y=.16
 landscape.setup(self)
 arcana.fragments=landscape.summit_fragments()
 arcana.index_fragments()
 cover_budget()
 plinth_grain=landscape.noise_map
 impacts.setup(self,landscape.noise_map)
 var screen=QuadMesh.new()
 screen.size=Vector2(2.,2.)
 var pass_material=ShaderMaterial.new()
 pass_material.shader=preload("res://daylight.gdshader")
 pass_material.set_shader_parameter("relief_map",range_map)
 pass_material.set_shader_parameter("clouds",landscape.noise_map)
 for surface in [meadow,enamel]: Surfaces.bind(surface,"riverbed","res://art/surfaces/shingle.png")
 for surface in [ocean,meadow,pass_material]: Surfaces.bind(surface,"swell_map","res://art/surfaces/swell.png")
 pass_material.render_priority=-120
 screen.material=pass_material
 daylight=mesh_node(screen,Vector3.FORWARD,cam)
 daylight.extra_cull_margin=16384.
 daylight.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var gradient=GradientTexture2D.new()
 gradient.fill=GradientTexture2D.FILL_RADIAL
 gradient.fill_from=Vector2(.5,.5)
 gradient.fill_to=Vector2(1,.5)
 gradient.gradient=Gradient.new()
 gradient.gradient.colors=PackedColorArray([Color(.06,.045,.08,.78),Color(.05,.04,.07,.36),Color(.05,.04,.07,0.)])
 gradient.gradient.offsets=PackedFloat32Array([0,.43,1])
 shade.material=mat(Color.WHITE)
 shade.material.albedo_texture=gradient
 shade.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 shade.material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 veil=mesh_node(Landscape.sheet(Isles.EXTENT),Vector3.UP*.07)
 var m=ShaderMaterial.new()
 m.shader=preload("res://veil.gdshader")
 m.set_shader_parameter("visibility_map",fog_texture)
 veil.material_override=m
 veil.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

var fields=[]
var beacon
func field(index,p,r,col,progress,objective,quiet=false,friendly=false):
 if index==fields.size():
  var plane=PlaneMesh.new()
  var node=mesh_node(plane,Vector3.ZERO)
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var shader=ShaderMaterial.new()
  shader.shader=preload("res://telegraph.gdshader")
  node.material_override=shader
  fields.append(node)
 var obj=fields[index]
 obj.visible=true
 obj.position=pos(p,.12+index*.009)
 obj.scale=Vector3(r,1,r)
 obj.material_override.set_shader_parameter("tint",col)
 obj.material_override.set_shader_parameter("progress",progress)
 obj.material_override.set_shader_parameter("shrine",objective)
 obj.material_override.set_shader_parameter("quiet",quiet)
 obj.material_override.set_shader_parameter("friendly",friendly)

func wall_angle(p):
 return 2.4*roundf(p.x*1.63+p.y*2.47)

func draw_wall_preview(sections):
 for i in sections.size():
  if i==wall_ghosts.size():
   var ghost=mesh_node(kit["wall0"],Vector3.ZERO)
   ghost.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   ghost.material_override=ShaderMaterial.new()
   ghost.material_override.shader=preload("res://wall_preview.gdshader")
   wall_ghosts.append(ghost)
  var section=sections[i]
  var obj=wall_ghosts[i]
  obj.visible=true
  obj.position=pos(section.p)
  obj.rotation.y=wall_angle(section.p)
  obj.material_override.set_shader_parameter("tint",Color("4fffc0") if section.free else Color("ff5148"))
 for i in range(sections.size(),wall_ghosts.size()): wall_ghosts[i].visible=false

func draw_fields(sim,me):
 draw_wall_preview(spell_preview.get("walls",[]))
 if not beacon:
  var crystal=CylinderMesh.new()
  crystal.radial_segments=5
  crystal.top_radius=0.
  crystal.bottom_radius=.46
  crystal.height=.81
  beacon=mesh_node(crystal,Vector3.ZERO)
  beacon.material_override=mat(Color.GOLD)
  beacon.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  beacon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var lower=mesh_node(crystal,Vector3.DOWN*.81,beacon)
  lower.rotation.x=PI
  lower.material_override=beacon.material_override
  lower.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var index=0
 var s=sim.shrine
 beacon.visible=me>=0 and s.owner<0 and sim.clock>=s.opens-10
 if beacon.visible:
  var col=Color("ffcc52")
  if absf(s.progress)>.01: col=Color("36eadf") if s.progress>0 else Color("ff6753")
  if s.contested: col=Color("ff9947")
  beacon.material_override.albedo_color=col
  beacon.position=pos(s.p,4.25+.21*sin(sim.clock*2.))
  beacon.rotation=Vector3(.1,sim.clock*1.8,.24)
  field(index,s.p,sim.SHRINE_RADIUS,col,absf(s.progress)/sim.HOLD_SECONDS,true)
  index+=1
 if me>=0:
  var team=sim.u[me].t
  if inspect_aura:
   var leader=sim.u[Roster.slot(team,Roster.WARRIOR)]
   if leader.hp>0:
    field(index,leader.p,sim.Warrior.AURA_RADIUS,sim.Warrior.COLORS[leader.lineage],.2,true)
    index+=1
  var altar=sim.Rescue.shrine(team)
  var carrying=sim.Rescue.carried(sim,sim.u[me])!=null
  field(index,altar,sim.Rescue.RADIUS,sim.Rescue.LIGHT,.9 if carrying else .12,true,not carrying)
  index+=1
  for id in Roster.heroes(team):
   var body=sim.u[id]
   if sim.Rescue.fallen(body) and not body.has("carrier"):
    field(index,body.p,1.6,Color("ffca66"),body.respawn/body.respawn_time,true)
    index+=1
  for order in sim.rallies[team].values():
   if order.ends<=sim.clock: continue
   field(index,order.p,2.4,Color("ffd36b"),(order.ends-sim.clock)/(order.ends-order.started),true)
   index+=1
  if not spell_preview.is_empty():
   var preview=spell_preview
   var user=sim.u[me]
   if preview.get("casting",false) and user.lineage==Roster.Race.DWARF and user.spell.get("action",-1) in [0,1]:
    var reach=(sim.Wizard.HEAL_RADIUS if user.spell.action==0 else sim.Wizard.RADIUS)[user.lineage]+user.spell.rad
    for center in sim.Wizard.Resonance.anchors(sim,user,preview.q,reach):
     field(index,center,sim.Wizard.Resonance.AURA,sim.Wizard.Resonance.STONE,.5,true)
     index+=1
   if preview.walls and user.lineage==Roster.Race.ORC:
    field(index,preview.q,sim.Wizard.Resonance.EYE,sim.Wizard.Resonance.BOLT,.65,true)
    index+=1
   if preview.get("casting",false) and not preview.walls:
    var caster=sim.u[me]
    var spell=caster.spell
    if spell and spell.action!=sim.Cmd.SECONDARY:
     var radius=1.5
     if spell.has("charge"):
      radius=sim.Arcana.drain_radius(spell)
      field(index,preview.aim,sim.Arcana.ORB_RADIUS,Color.AQUAMARINE,.4,true)
      index+=1
     elif sim.Arcana.human(caster) and spell.slot==3 and spell.action==3: radius=sim.Arcana.RANGE
     elif sim.Wizard.Forest.elf(caster) and spell.action<=3:
      radius=[sim.Wizard.Forest.RAIN+spell.rad,0.,sim.Wizard.Forest.REST,sim.Wizard.Forest.RAISE][spell.slot]
     elif spell.action==sim.Cmd.PRIMARY: radius=sim.Wizard.HEAL_RADIUS[caster.lineage]+spell.rad
     elif spell.action>=sim.Cmd.FROST: radius=sim.Wizard.SHIFT_RADIUS[spell.slot]
     var tint=Color("ff625a") if spell.has("charge") else sim.Wizard.SHIFT_COLOR[spell.slot]
     field(index,spell.q,radius,tint,sim.Wizard.progress(spell,sim.clock),true)
     index+=1
   elif preview.get("shift",false):
    for slot in [1,2,3]:
     if not user.ranks[slot]: continue
     field(index,sim.u[me].p if slot==1 else preview.q,sim.Wizard.SHIFT_RADIUS[slot],sim.Wizard.SHIFT_COLOR[slot],.32,true)
     index+=1
   elif preview.get("arcana",false):
    var reach=sim.Arcana.RANGE if preview.raising else (sim.Arcana.ORB_RADIUS if sim.Arcana.orb_ready(sim.u[me],sim.clock) else 2.5)
    field(index,preview.q,reach,Color("e7bf79") if preview.raising else Color("89caff"),.5,true)
    index+=1
   elif preview.get("raising",false):
    field(index,preview.q,sim.Wizard.Forest.RAISE,Color("b6ff83"),.65,true)
    index+=1
   elif preview.walls:
    for section in preview.walls:
     field(index,section.p,sim.STATS.wall[5],Color("52ffbd") if section.free else Color("ff5148"),.5,true)
     index+=1
   else:
    field(index,preview.q,.68,Color("85dcff"),.35,true)
    index+=1
    if preview.site and sim.u[me].lineage!=Roster.Race.DWARF:
     field(index,preview.site.p,2.,Color("79ff8b"),.3,true)
     index+=1
  for slot in [2,6]:
   var mage=sim.u[slot]
   if slot==me or mage.hp<=0: continue
   var drain=mage.get("drain",{})
   var active_spell=mage.get("spell",{})
   if active_spell.has("charge") and (mage.t==team or (sight.detects(mage) and in_sight(active_spell.q))):
    drain={p=active_spell.q,r=sim.Arcana.drain_radius(active_spell)}
   if drain:
    field(index,drain.p,drain.r,Color("ff5955"),.7,true)
    index+=1
  for slot in [1,5]:
   var owner=sim.u[slot]
   if owner.haven_until>sim.clock and (owner.t==team or in_sight(owner.haven)):
    var hue=Color("55edcb") if owner.t==team else Color("ff7755")
    field(index,owner.haven,sim.Shooter.RADIUS,hue,(owner.haven_until-sim.clock)/5.,true)
    index+=1
  for strike in sim.strikes:
   if strike.get("cloud",false): continue
   var ally=sim.strike_team(strike)==team
   if not ally and not in_sight(strike.p): continue
   var col=Color("53ddff") if ally else Color("ff3e15")
   field(index,strike.p,strike.r,col,1.-(strike.ends-sim.clock)/strike.duration,false,false,ally)
   index+=1
  for id in Roster.SIZE:
   var a=sim.u[id]
   if a.recall>0 and (a.t==team or sight.detects(a)):
    field(index,a.p,1.65,Color.AQUAMARINE,1.-a.recall/sim.RECALL_SECONDS,true)
    index+=1
 for i in range(index,fields.size()): fields[i].visible=false

# Shared by the 3D scene, HUD and map. Rebuild from the current snapshot
# before rendering, never use this display cache for gameplay decisions.
var sight=preload("res://sight.gd").new()
var sight_team=-1
var scouting=preload("res://scouting.gd").new()

func in_sight(p:Vector2)->bool:
 return sight.contains(p)

# Only nearby visible characters can be obscured. Project the canopy
# segment onto the map's vertical axis instead of scanning all units per tree.
var hero_points:Array[Vector2]=[]
var worker_points:Array[Vector2]=[]

func prepare_canopy(sim,units,team,king):
 hero_points.clear()
 worker_points.clear()
 for id in Roster.SIZE:
  var hero=sim.u[id]
  if hero.hp>0 and (hero.t==team or sight.detects(hero)): hero_points.append(hero.p)
 if king:
  for b in units:
   if b.k=="villager" and b.t==team and b.hp>0: worker_points.append(b.p)

func obscures(p:Vector2,points:Array[Vector2],radius:float,span=4.2)->bool:
 for q in points:
  var dx=q.x-p.x
  if absf(dx)>=radius: continue
  var dy=q.y-clampf(q.y,p.y-span,p.y)
  if dx*dx+dy*dy<radius*radius: return true
 return false

# Cache the exact integer disk for each sight radius. A masked blit clears
# only its interior, preserving holes from overlapping observers.
func reveal_disk(center:Vector2i,r:int):
 var stamp=fog_stamps.get(r)
 if not stamp:
  var side=2*r+1
  var mask=Image.create(side,side,false,Image.FORMAT_RGBA8)
  var blank=Image.create(side,side,false,Image.FORMAT_RGBA8)
  for j in range(-r,r+1):
   var w=int(sqrt(r*r-j*j))
   mask.fill_rect(Rect2i(r-w,j+r,2*w+1,1),Color.WHITE)
  stamp=[blank,mask]
  fog_stamps[r]=stamp
 fog.blit_rect_mask(stamp[0],stamp[1],Rect2i(Vector2i.ZERO,stamp[0].get_size()),center-Vector2i(r,r))

# Bodies outside the rescue system are cosmetic only. Retain an already
# rendered rig only when a visible death burst confirms its disappearance.
func retire_models(sim,menu,between):
 var changed=last_match!=sim.get_instance_id()
 last_match=sim.get_instance_id()
 for i in range(departures.size()-1,-1,-1):
  var entry=departures[i]
  var age=sim.clock-entry.at+between
  entry.age=age
  var mount=entry.node.champion_rig.steed
  # Keep nearby infantry through the same aftermath as the fallen mount.
  # Stagger the exit within the existing per-tier departure budget.
  var troop=entry.id>=Roster.SIZE and not mount
  var lifetime=5.5 if mount else (4.6+.86*fmod(entry.id*.618034,1.) if troop else 1.65)
  if menu or changed or age>=lifetime or not in_sight(entry.node.last_site):
   entry.node.queue_free()
   departures.remove_at(i)
   continue
  # An unmounted unit loses its footing before the longer mounted roll.
  entry.node.fall(entry.id,age*1.36 if troop else age)
  var glint=.24 if cam.projection==Camera3D.PROJECTION_ORTHOGONAL else .13
  if age>glint and entry.node.champion_rig.mesh.material_overlay:
   entry.node.champion_rig.mesh.material_overlay=null
   if mount: mount.body.material_overlay=null
  if mount:
   formation.landing_contacts(entry.node)
  else:
   var fade=smoothstep(lifetime-(.83 if troop else .51),lifetime,age)
   entry.node.position.y=entry.floor_y-.64*fade
   if troop: formation.fallen_contact(entry.node,1.-fade)
 var deaths=[]
 if not menu and not changed:
  for effect in sim.effects:
   if effect[2]==sim.Rescue.FALL and in_sight(effect[0]): deaths.append(effect[0])
 for id in models.keys():
  var b=sim.u.get(id)
  if b and (deaths.is_empty() or b.hp>0 or b.get("hidden",false) or (id<Roster.SIZE and b.t==sight_team)): continue
  var n=models[id]
  if not deaths.is_empty() and n is Gait and n.champion_rig and (n.visible or n.has_meta("instanced")):
   var confirmed=n.last_site in deaths or (b and b.p in deaths)
   if confirmed and departures.size()<[3,6,10,16][detail] and in_sight(n.last_site):
    if n.has_meta("instanced"):
     # The batch advanced stride without updating the skeleton. Sample it
     # once at handoff, only for confirmed deaths within the visible budget.
     n.champion_rig.animate(n,null,0.)
     n.remove_meta("instanced")
     n.visible=true
    n.fall(id,0.)
    n.contact_reaction({p=n.last_site},sim.effects,sight)
    impacts.contact_burst(n,n.champion_rig.steed!=null,detail,true)
    n.champion_rig.mesh.material_overlay=flash
    if n.champion_rig.steed:
     n.champion_rig.steed.body.material_overlay=flash
    departures.append({node=n,id=id,at=sim.clock,age=0.,floor_y=n.position.y})
    models.erase(id)
    continue
  if not b:
   n.queue_free()
   models.erase(id)

# The party camera faces north. Even when the upper rays graze the
# horizon, units behind the eye cannot appear in the view. Keep room
# for casters and tall roofs beyond the visible ground.
func follow_bounds():
 var eye=Vector2(cam.position.x,cam.position.z)
 var ray=cam.project_ray_normal(Vector2.ZERO)
 var reach=minf(cam.position.y/maxf(.001,-ray.y),cam.far/maxf(.001,-ray.dot(cam.basis.z)))
 var side=maxf(86.,absf(ray.x)*reach+32.)
 var north=maxf(86.,-ray.z*reach+32.)
 return Rect2(eye-Vector2(side,north),Vector2(side*2.,north+86.))

func render(sim,me,dt):
 character_maps.pump()
 label_units.clear()
 troop_steps.clear()
 hoof_steps.clear()
 var units=sim.u.values()
 if water_sites.is_empty():
  for site in units:
   if site.k=="water": water_sites.append(site.p)
  if not water_sites.is_empty(): pasture.exclude_springs(water_sites)
  if water_sites.size()==20: daylight.mesh.material.set_shader_parameter("springs",water_sites)
 sight_team=sim.u[me].t if me>=0 else -1
 sight.rebuild(sim,units,sight_team)
 scouting.observe(units,sight,sight_team,sim.clock)
 arcana.terrain(self,sim,units,sight_team)
 arcana.magic(self,sim,sight_team)
 draw_fields(sim,me)
 var menu = me<0
 var between=damage.between if not menu and damage.last_clock==sim.clock else 0.
 forest_art.weather(self,sim,sight_team,menu)
 var role=-1 if menu else sim.u[me].role
 var overhead=cam.projection==Camera3D.PROJECTION_ORTHOGONAL
 pasture.follow(cam,detail,menu)
 pasture.track(sim.u[me] if not menu and not eagle else null,dt)
 impacts.start_smoke()
 var far_zoom=overhead and cam.size>(33. if wide else 37.)
 if wide!=far_zoom or overhead_cover!=overhead:
  wide=far_zoom
  overhead_cover=overhead
  apply_budget(detail)
 cam.environment.fog_enabled=not overhead
 cam.environment.fog_depth_end=178 if not menu else 112
 var t = 0 if menu else sim.u[me].t
 supplies.draw(self,sim,me)
 view_model.visible=not menu and sim.winner<0 and not eagle and role==Roster.SHOOTER
 if view_model.visible:
  var owner=sim.u[me]
  view_model.visible=not (owner.scope and owner.weapon==1) if owner.hp>0 else damage.show_hands and damage.down<.46
 if view_model.visible and sim.u[me].hp<=0:
  # The simulation may already have selected a different slot for revival.
  view_model.transform=damage.held_pose
  view_model.halo.visible=false
  damage.hands(view_model)
 if not hoard:
  hoard=mesh_node(kit.hoard2,pos(sim.Dragon.DEN+Vector2(0,-4.6)))
 hoard.visible=not menu and sim.Dragon.awake(sim) and in_sight(sim.Dragon.DEN)
 veil.visible=not menu
 fog_time-=dt
 if not menu and fog_time<=0:
  fog_time=.18
  fog.fill(Color(.04,.08,.17,.72))
  for i in sight.observers.size():
   reveal_disk(Vector2i(sight.observers[i])+Isles.HALF,roundi(sqrt(sight.radii[i])))
  fog_texture.update(fog)
 dragon_mouth=Vector3.ZERO
 var follow=Roster.click_hero(role) and not menu and sim.winner<0 and following
 var cutaway=overhead and not menu
 # The same foliage shader covers scenery, harvestable trees and living guardians.
 var hero_depth=cam.position.distance_to(pos(sim.u[me].p,.85)) if follow else 0.
 for material in foliage_materials:
  material.set_shader_parameter("hero_depth",hero_depth)
 if not menu: prepare_canopy(sim,units,t,cutaway and role==Roster.KING)
 var tree_focus=pos(sim.u[me].p) if follow else cam.position
 var tree_range=[0.,700.,1550.,2500.][detail]
 # The opaque fog ends at 178 m. Use a conservative border beyond it
 # for shadows, oversized scenery and interpolated actors. In hero view
 # the top ray also hits ground, so most of the valley is out of frame.
 var bounds=Rect2()
 var clipped=not menu
 # The King looks north from a fixed angle. Include a generous border
 # for canopy, shadow casters, terrain height and interpolated poses.
 if cutaway:
  var screen=cam.get_viewport().get_visible_rect().size
  var corner=point(Vector2.ZERO)
  bounds=Rect2(corner,point(screen)-corner).abs().grow(32.)
 elif clipped:
  var eye_xz=Vector2(cam.position.x,cam.position.z)
  bounds=Rect2(eye_xz,Vector2.ZERO).grow(211.)
  if Roster.click_hero(role) or eagle:
   bounds=follow_bounds()
 var overhead_batch=cam.size>=[16.,24.,31.,36.][detail]
 var batch_distance=[5.,11.,17.,23.][detail]
 var eye=Vector2(cam.position.x,cam.position.z)
 formation.start(arcana.crowns)
 if not menu: formation.index_saddles(units,t,sight,arcana.crowns)
 retire_models(sim,menu,between)
 impacts.collect_blasts([] if menu else sim.effects,sight)
 for b in units:
  var existing=models.get(b.id)
  if b.hp<=0 and not existing and (b.t!=t or b.id>=Roster.SIZE): continue
  var outside=clipped and not bounds.has_point(b.p)
  if outside and existing and b.id>=Roster.SIZE and not b.has("royal"):
   if existing.visible: existing.visible=false
   if existing.has_meta("instanced"): existing.remove_meta("instanced")
   continue
  var variant=b.t
  if b.k in REALMS:
   var race=preview_race if menu and preview_race>=0 else sim.crowns[b.t].race
   if b.k=="shooter": race=b.lineage
   variant+=2*race
  if b.k=="warrior" or b.k=="wizard":
   variant+=2*b.lineage
  var household=b.has("royal") and requested>0
  var visual_variant=variant+6 if household else variant
  if existing and existing.get_meta("variant")!=visual_variant:
   existing.queue_free()
   existing=null
  if not existing:
   var model_key=b.k+str(variant)
   if b.k=="settlement": model_key="palace"+str(b.t+2*sim.crowns[b.t].race)
   if b.k=="foundation":
    var kind="palace" if b.blueprint=="settlement" else b.blueprint
    model_key=kind+str(b.t+2*sim.crowns[b.t].race if kind in REALMS else b.t)
   if b.k=="rampart" or b.get("blueprint")=="rampart": model_key="curtain2"
   if b.has("camp"): model_key=sim.Guardians.MODELS[b.kind]
   if b.k=="treant" and b.get("school",-1)==Roster.Race.DWARF: model_key="golem"+str(b.t)
   if b.k in ["warrior","wizard"]:
    model_key=(MAGES if b.k=="wizard" else FIGHTERS)[b.lineage]+str(b.t)
   if b.k=="tree":
    # Coherent stands of trees, with a few younger trees at each edge.
    # Sample once per model. Keep species stable across detail changes.
    var stand=sin(b.p.x*.164+b.p.y*.097)+cos(b.p.y*.248-b.p.x*.051)
    var autumn=stand+.16*(b.id%5)>.89
    if b.id%3==0: model_key="copper2" if autumn else "coppice2"
    elif autumn: model_key="maple2"
   var node
   if b.k in ["warship","transport"]:
    node=ShipModel.build(self,b)
   elif b.k=="vine":
    node=forest_art.vines(self,b)
   elif b.k in ["dragon","whelp"]:
    node=Veyra.new()
    add_child(node)
    node.position=pos(b.p)
    node.assemble(self,b.k=="whelp")
   elif kit.has(model_key+"-1") or model_key.left(-1) in ["treant","golem"]:
    node=Gait.new()
    node.team=b.t
    add_child(node)
    node.position=pos(b.p)
    var costume=Gait.Champion.HOUSEHOLD[variant/2]+str(b.t) if household else model_key
    node.assemble(self,costume,b.id)
   else:
    node=mesh_node(kit[model_key],pos(b.p))
   if b.k=="farm":
    mesh_node(kit.wheat0,Vector3.UP*.23,node).name="Wheat"
   elif b.k=="villager":
    mesh_node(kit.grain0,Vector3(0,1.18,-.36),node).name="Grain"
   if b.k=="mountain": node.extra_cull_margin=.52
   if b.k=="water":
    var lilies=mesh_node(kit.spring_bank,Vector3.ZERO,node)
    lilies.name="Rushes"
    lilies.rotation.y=b.id*2.4
    lilies.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   if b.k=="tree":
    var conifer=cos(.129*b.p.x-.195*b.p.y)+sin(.085*b.p.y+.119*b.p.x)
    if conifer+.23*(b.id%4)>(.59 if absf(b.p.y)>26. else 1.1): model_key="spruce"+str(b.id%3)
    var russet=model_key in ["maple2","copper2"]
    node.set_meta("distant_tree","young_fir" if model_key.begins_with("spruce") else ("autumn2" if russet else "grove2"))
    var height=.94+.13*sin(b.p.x*.27-b.p.y*.11)+.044*(b.id%4)
    node.set_meta("growth",Vector3(1.,height,1.)*(.79+.065*(b.id%7)))
    var plants=mesh_node(litter[int(russet)],Vector3.ZERO,node)
    plants.name="Woodland"
    plants.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    plants.visibility_range_end=25.
    plants.visibility_range_end_margin=2.
    node.set_meta("tree_mesh",model_key)
    node.mesh=kit[model_key]
   if b.get("blueprint",b.k) in Architecture.HALLS:
    foundation_skirt(node,"foundation" if b.k=="foundation" else "hall")
   node.set_meta("variant",visual_variant)
   if b.k in formation.TROOPS: node.set_meta("formation_key",model_key)
   node.rotation.y=b.id*2.4 if b.k in sim.SITES else b.face
   if not menu and b.k in ["cavalry","scout"] and node is Gait:
    node.rotation.y=formation.resting_heading(node,b.face)
   var shadow=mesh_node(shade,Vector3.UP*.034,node)
   shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   if (b.k in formation.TROOPS and not b.has("royal")) or (b.k=="villager" and node is Gait):
    shadow.visible=false
   elif b.k=="dragon":
    node.ground_contact(shadow)
   elif (b.id<Roster.SIZE or household) and node is Gait and node.champion_rig:
    node.bind_shadow(shadow)
   else:
    shadow.scale*=maxf(.69,b.r*1.53)
   if b.k=="tree": node.scale*=.79+.065*(b.id%7)
   if b.has("camp"):
    node.scale*=sim.Guardians.SIZES[b.kind]
    if b.kind!=4: guardian_crystals(node,sim.Guardians.COLORS[b.kind])
   if b.k=="rampart": node.scale=Vector3(.61,1.,1.4)
   if b.k=="settlement": node.scale*=.69
   if b.has("gate"): node.scale*=Vector3(1.76,sim.Garrison.GATE_SCALE,1.76)
   # The shield already distinguishes the watch. Keep it below the
   # shooter eye line at rest and vary stature independently of pose.
   if b.has("royal"): node.scale*=1.035+.039*sin(b.id*2.41)
   if b.id<Roster.SIZE: node.scale*=Roster.HERO_SCALE
   if b.k in ["warrior","wizard"]: node.scale*=fighter_size(b.lineage)
   if b.k=="treant" and b.has("school"): node.scale*=[.84,1.,1.,.62][b.school]
   if b.k=="tower": tower_art.setup(self,node,b,variant)
   elif b.k in REALMS and b.k!="siege":
    if variant>=4: node.scale*=Vector3(1.09,.87,1.09)
    elif variant>=2: node.scale*=Vector3(.95,1.1,.95)
   if b.k=="warrior" and node is Gait:
    var kit_fx=preload("res://warrior_visual.gd").new()
    kit_fx.setup(node)
    node.set_meta("martial",kit_fx)
   models[b.id]=node
   existing=node
  var n=existing
  # A rescue can return a carried hero directly to an offscreen base.
  if b.id<Roster.SIZE and b.hp>0 and n is Gait and n.collapse: n.recover()
  if outside:
   if n.visible: n.visible=false
   if n.has_meta("instanced"): n.remove_meta("instanced")
   continue
  if b.id<Roster.SIZE and not menu and b.t==t and sim.Rescue.fallen(b):
   n.visible=not b.has("carrier") and not (b.id==me and role==Roster.SHOOTER and not eagle)
   if n is Gait and n.champion_rig:
    n.position=pos(b.p)
    n.rotation=Vector3(0,b.face,0)
    n.fall(b.id,b.respawn_time-b.respawn+between)
    for prop in n.champion_rig.equipment: prop.visible=not b.has("carrier")
   else:
    n.position=pos(b.p,.48)+Vector3(0,0,-1.1)
    n.rotation=Vector3(PI*.5,0.,0.)
   continue
  if b.id<Roster.SIZE and (n.rotation.x!=0. or n.rotation.z!=0.):
   n.rotation=Vector3(0,b.face,0)
   n.position=pos(b.p)
  var shown=b.hp>0 and (menu or b.t==t or (b.k in sim.SITES and not b.has("sapling")) or b.k=="palace" or sight.detects(b))
  if b.id==me and b.k=="shooter" and not eagle:
   shown=false
   if b.hp>0 and n is Gait:
    # Keep the same stride in eagle view and first person without skinning
    # the hidden body. Drive hand sway from displacement, even at a wall.
    var target=pos(b.p)
    var snap=target.distance_squared_to(n.position)>25.
    var delta=Vector3.ZERO if snap else (target-n.position)*(1.-exp(-18.*dt))
    n.position=target if snap else n.position+delta
    var distance=Vector2(delta.x,delta.z).length()/maxf(.65,n.scale.y)
    n.recover()
    var contact=n.ground_step(distance,b.lift/maxf(.65,n.scale.y),dt)
    if contact and not b.prone:
     footstep.emit(b)
     if sim.Vale.submerged(b.p): impacts.splash(n.position,detail)
     elif detail>=2:
      var heel=n.position+cam.basis.x*(.105 if sin(n.phase)>0. else -.105)
      impacts.footfall(heel,cam.rotation.y,false,detail,arcana)
    if view_model.visible:
     view_model.style(b,sim.clock,dt,n,delta)
     damage.held_pose=view_model.transform
     damage.hands(view_model)
  if not menu and b.has("gate") and b.t==t and role==Roster.SHOOTER and b.p.distance_to(sim.u[me].p)<3.: shown=false
  if follow and (b.k in sim.BASES or b.k=="wall"):
   # Only cut away scenery between the camera and the hero at blocking height.
   var offset=b.p-sim.u[me].p
   var top=7. if b.k=="palace" else 5.
   if offset.y>0. and offset.y<eye.y-sim.u[me].p.y and absf(offset.x)<b.r+1.:
    if (offset.y-b.r)*-tan(cam.rotation.x)<top: shown=false
  if shown and not eagle and role==Roster.SHOOTER and b.t==t:
   var delta_p=b.p-sim.u[me].p
   if delta_p.length_squared()<.95*.95:
    shown=false
   elif b.id<Roster.SIZE and delta_p.length_squared()<1.6*1.6:
    # Clear a close allied cloak only when directly across the reticle.
    var sightline=Vector2(-cam.basis.z.x,-cam.basis.z.z).normalized()
    if delta_p.dot(sightline)>0. and absf(delta_p.cross(sightline))<.42: shown=false
  var batchable=b.k in formation.TROOPS and not b.has("royal") and not menu
  if not shown or not batchable:
   n.visible=shown
   if n.has_meta("instanced"): n.remove_meta("instanced")
  if not shown: continue
  label_units.append(b)
  if b.k in sim.SITES: n.position.y=arcana.height(b.p)
  if b.k=="water": n.get_node("Rushes").visible=detail>=2 and not wide
  if b.k=="tree":
   var far=detail==0 or wide or (not overhead and tree_focus.distance_squared_to(n.position)>tree_range)
   n.get_node("Woodland").visible=detail>=2 and not overhead and not far
   var key=n.get_meta("tree_mesh")
   if far: key=n.get_meta("distant_tree")
   if n.mesh!=kit[key]: n.mesh=kit[key]
   # Keep full-size trees in hero views. Only the strategy camera compresses them.
   var blocked=cutaway and (obscures(b.p,hero_points,2.5,4.2) or (absf(b.p.x)>55. and obscures(b.p,worker_points,2.7)))
   var target_scale=Vector3(.45,.12,.45) if blocked else Vector3.ONE
   target_scale*=n.get_meta("growth")
   if not n.scale.is_equal_approx(target_scale): n.scale=n.scale.lerp(target_scale,minf(1.,dt*16.))
  if b.k=="foundation":
   Architecture.construction(n,b,kit,detail)
  if b.k in Architecture.HALLS or (b.k=="foundation" and b.blueprint in Architecture.HALLS):
   pasture.plots.append(b.p)
  if not menu and detail>=2 and not wide and b.k in ["armory","palace","settlement","stable","academy","tower"]:
   if n.position.distance_squared_to(cam.position)<6400. and (b.t==t or in_sight(b.p)):
    impacts.building_smoke(n,b)
  if b.k=="villager": n.get_node("Grain").visible=b.cargo>0
  if b.k=="farm":
   var height=1. if b.crop>0 else .52
   n.get_node("Wheat").scale.y=height
  if b.k in sim.SITES: continue
  if batchable: n.clear_stumble()
  var goal = pos(b.p)
  if batchable and b.k in ["cavalry","scout"]:
   goal=pos(formation.mount_space(b.p,b.face,n.scale.z,hero_points))
   if not n.initialized: n.position=goal
  if b.k in ["siege","warship","transport","whelp"]: goal.y=0.
  # A summit changes the floor in one frame. Its rise must not
  # trigger the long-distance teleport shortcut or damp a landing.
  var gap=goal.distance_squared_to(n.position)
  if n is Gait:
   gap=Vector2(goal.x-n.position.x,goal.z-n.position.z).length_squared()
  if gap>25.: n.position=goal
  var walking=gap>.0049 and gap<=25.
  var leader=b.has("camp") and b.kind!=4
  if leader:
   var orbit=n.get_node("Orbit")
   var casting=b.casting>sim.clock
   orbit.position.y=(2.4+.16*sin(sim.clock*3.))/n.scale.y
   orbit.rotation.y=sim.clock*1.7
   orbit.scale=Vector3.ONE*(1.55 if casting else .85)/n.scale.y
  var previous=n.position
  if b.k in ["warship","transport"]:
   goal.y=ShipModel.sail(n,b,sim.clock+between,dt)
   if detail>=2 and Vector2(goal.x-n.position.x,goal.z-n.position.z).length_squared()>.009:
    if sim.clock>=n.get_meta("next_wake",0.):
     impacts.splash(goal-n.basis.z*2.74-Vector3.UP*(goal.y+.724),detail)
     n.set_meta("next_wake",sim.clock+.16)
  elif not n is Gait and walking: goal.y=abs(sin(sim.clock*10+b.id))*.05
  var follow_rate=n.follow_rate() if batchable else (32. if b.k=="whelp" else 18.)
  if batchable and n.shock>0.:
   follow_rate=minf(follow_rate,n.steering_rate(b.k in ["cavalry","scout"]))
  n.position=n.position.lerp(goal,1.-exp(-follow_rate*dt))
  if n is Gait:
   # The gait poses jumps relative to its root. Keep that root on
   # the ground at the interpolated position, including on expiry.
   # Mounted rigs refine this height at both axles in align_mount.
   if not arcana.crowns or gap<.000001: n.position.y=goal.y
   elif b.k!="cavalry" and b.k!="scout":
    n.position.y=arcana.height(Vector2(n.position.x,n.position.z))
  if b.k=="tower":
   tower_art.update(n,b,dt,flash,detail>=2 and (cam.size<42. if overhead else cam.position.distance_squared_to(n.position)<45.*45.))
  elif b.k=="dragon":
   n.rotation.y=rotate_toward(n.rotation.y,b.face,2.87*dt)
  elif not menu and b.k in ["cavalry","scout"]:
   n.rotation.y=formation.mount_heading(n.rotation.y,formation.resting_heading(n,b.face,arcana,b.p),follow_rate,dt)
  elif batchable and b.k in ["soldier","archer"] and n is Gait:
   # Square both sides of a duel during windup. At five radians per
   # second the full resting angle clears before the contact frame.
   var engaged=b.wait>0. or b.hit>0. or n.contact_pending() or n.action>0.
   var bearing=b.face if walking or engaged else formation.foot_heading(n,b.face,b.id)
   var turn=lerp_angle(n.rotation.y,bearing,1.-exp(-minf(17.,follow_rate)*dt))
   n.rotation.y=rotate_toward(turn,bearing,5.*dt) if engaged else turn
  else:
   n.rotation.y=wall_angle(b.p) if b.k=="wall" else lerp_angle(n.rotation.y,b.face,1. if menu or b.k in sim.BASES else 1.-exp(-minf(17.,follow_rate)*dt))
  # Keep the follow camera in step with the rendered hero between snapshots.
  if b.id==me and follow:
   cam.position+=n.position-goal
   eye=Vector2(cam.position.x,cam.position.z)
  var overlay=(cart_flash if b.k=="siege" else flash) if b.hit>0 else null
  if b.k in ["dragon","whelp"]:
   var mouth=n.pose(sim,b,dt,between)
   if b.k=="dragon": dragon_mouth=mouth
  elif n is Gait:
   var mounted=b.k in ["cavalry","scout"]
   if batchable:
    formation.spread(n,b,arcana,mounted,dt,Vector2(goal.x,goal.z)-b.p,hero_points)
    previous+=n.stumble
   if mounted: formation.align_mount(n,arcana)
   if b.hit>n.last_hit:
    n.contact_reaction(b,sim.effects,sight)
    if not menu and (b.t==t or in_sight(b.p)): impacts.reaction(n,b,mounted,detail)
   n.last_site=b.p
   if batchable:
    var cheap=overhead_batch if overhead else cam.position.distance_squared_to(n.position)>batch_distance*batch_distance
    if cheap and formation.add(n.get_meta("formation_key"),n,b,n.position-previous,dt,arcana):
     formation.contact(n,mounted)
     if formation.stride_contact: record_stride(n,mounted)
     if formation.stride_contact and detail>=2 and cam.size<39. and overhead:
      var side=.19 if mounted else .12
      var sole=n.position+n.basis.x*(side if sin(n.phase)>0. else -side)
      if mounted: sole+=n.basis.z*.58
      if sim.Vale.submerged(b.p): impacts.splash(sole,detail)
      else: impacts.footfall(sole,n.rotation.y,mounted,detail,arcana)
     if not n.has_meta("instanced"): n.set_meta("instanced",true)
     n.visible=false
     continue
    n.visible=true
    if n.has_meta("instanced"): n.remove_meta("instanced")
   if b.k in ["king","soldier","archer"] and (n.alert_age<2. or not impacts.nearby_blasts.is_empty()):
    n.notice_blast(impacts.nearby_blasts,dt)
   if n.champion_rig: n.champion_rig.balance_grade(n,arcana)
   var prior_strike=n.strike
   var footfall=n.pose(b,n.position-previous,dt,overlay,sim.clock)
   if batchable:
    n.catch_weight(arcana,mounted)
    if not mounted: formation.avoid_mount(n,arcana,dt)
   elif menu and b.k in formation.TROOPS and not b.has("royal"): formation.contact(n,mounted)
   if not mounted and n.champion_rig and arcana.crowns and n.position.y>.015:
    if b.get("lift",0.)<=.001 and n.meditation<.01 and b.get("crawl",0.)<.01 and not b.has("carrier"):
     n.champion_rig.follow_ground(n,arcana)
     if n.ground_shadow: n.update_shadow(b,arcana)
   if batchable or b.k=="villager":
    var boots=not mounted and detail>=2 and not wide and formation.boot_contacts(n,arcana)
    formation.contact(n,mounted,boots)
   if mounted and n.champion_rig:
    if arcana.crowns and n.position.y>0.: n.champion_rig.steed.plant(n,arcana)
    if detail>=2 and not wide and not b.has("royal"): formation.hoof_contacts(n,arcana)
   if b.k=="villager" and n.building and n.strike>=.8 and prior_strike<.8:
    if detail>=2 and not wide and not menu: impacts.hammer(n)
   if b.k=="villager" and b.cargo>0:
    var grain=n.get_node("Grain")
    grain.position=Vector3(.046*sin(n.phase)*n.pace,1.18+.034*cos(2.*n.phase)*n.pace,-.36)
    grain.rotation=Vector3(.22*n.burden,.08*sin(n.phase)*n.pace,-.065*n.turn)
   if b.k=="warrior": n.get_meta("martial").update(n,b,sim.clock,between)
   if footfall and not menu and not b.get("prone",false):
    if b.id==me: footstep.emit(b)
    elif batchable: record_stride(n,mounted)
    if sim.Vale.submerged(b.p): impacts.splash(n.contact_point(),detail)
    elif detail>=2:
     var heel=n.contact_point()
     if mounted and n.champion_rig:
      var steed=n.champion_rig.steed
      for front in [true,false]:
       if front and steed.rise>.08: continue
       heel=steed.landing(front,n.phase)
       heel.y=arcana.support(Vector2(heel.x,heel.z))
       impacts.footfall(heel,n.rotation.y,true,detail,arcana)
     else:
      heel.y=arcana.support(Vector2(heel.x,heel.z))
      impacts.footfall(heel,n.rotation.y,mounted,detail,arcana)
  else:
   n.material_overlay=overlay
 # Attach after interpolation so both meshes move together between snapshots.
 if not menu:
  for id in Roster.heroes(t):
   var b=sim.u[id]
   if not b.has("carrier") or not models.has(id) or not models.has(b.carrier): continue
   var helper=models[b.carrier]
   var passenger=models[id]
   passenger.visible=not (b.carrier==me and role==Roster.SHOOTER)
   var yaw=helper.rotation.y
   if passenger is Gait and passenger.collapse:
    passenger.fall(id,1.)
    passenger.rotation=Vector3(0.,yaw+PI*.5,0.)
    passenger.position=helper.position+Vector3(0.,1.55,-.46).rotated(Vector3.UP,yaw)
   else:
    passenger.rotation=Vector3(0.,yaw,-PI*.5)
    passenger.position=helper.position+Vector3(-1.16,1.87,-.46).rotated(Vector3.UP,yaw)
 formation.finish()
 pasture.update_plots(water_sites)
 if not menu and not sim.effects.is_empty(): effects_ready.emit(sim.effects,sight)
 impacts.render(self,sim.effects,dt,menu,detail)

func record_stride(actor,mounted):
 var point=Vector2(actor.position.x,actor.position.z)
 if mounted: hoof_steps.append(point)
 else: troop_steps.append(point)

func fighter_size(race):
 return [Vector3.ONE,Vector3(.94,1.07,.94),Vector3(.94,.84,.94),Vector3(1.12,1.04,1.12)][race]

static func portrait_model(race,team,role):
 if role==Roster.WARRIOR: return FIGHTERS[race]+str(team)
 if role==Roster.WIZARD: return MAGES[race]+str(team)
 return Roster.ROLES[role]+str(team+2*race)

func showcase(race,team,time,role):
 studio.visible=race>=0
 if champion: champion.visible=race>=0
 if race<0: return
 var mage=role==2
 var model=portrait_model(race,team,role)
 if featured!=model:
  featured=model
  if champion: champion.queue_free()
  champion=Node3D.new()
  cam.add_child(champion)
  preview_actor=Gait.new()
  champion.add_child(preview_actor)
  preview_actor.assemble(self,model,0)
  preview_actor.scale=fighter_size(race) if role in [0,2] else Vector3.ONE
  for piece in preview_actor.find_children("*","MeshInstance3D",true,false):
   piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  for j in 3:
   var base=CylinderMesh.new()
   base.radial_segments=40
   base.top_radius=1.06+j*.045
   base.bottom_radius=base.top_radius+.04
   base.height=[.1,.04,.14][j]
   var marble=ShaderMaterial.new()
   marble.shader=preload("res://plinth.gdshader")
   marble.set_shader_parameter("tier",j)
   marble.set_shader_parameter("noise_map",plinth_grain)
   marble.set_shader_parameter("inlay",preload("res://warrior.gd").COLORS[race])
   base.material=marble
   var disc=mesh_node(base,Vector3.DOWN*[.05,.12,.21][j],champion)
   disc.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 preview_actor.breath_time=time*2.35
 preview_actor.pose({k=["warrior","shooter","wizard","king"][role],wait=0.,hit=0.},Vector3.ZERO,0.,null)
 var viewport_size=get_viewport().get_visible_rect().size
 var anchor=Vector2(viewport_size.x*.5+266,(viewport_size.y-324)*.81)
 champion.global_position=cam.project_position(anchor,4.)
 var profile=[.63,.59,.72,.61] if mage else [.75,.68,.82,.68]
 champion.scale=Vector3.ONE*profile[race]*.87*(viewport_size.y-400.)/500.*900./viewport_size.y
 champion.rotation=Vector3(.18,-.35+.32*sin(time*.63),0)

func point(pixel):
 var origin = cam.project_ray_origin(pixel)
 var ray = cam.project_ray_normal(pixel)
 return arcana.ground(origin,ray)

func _exit_tree():
 character_maps.close()
