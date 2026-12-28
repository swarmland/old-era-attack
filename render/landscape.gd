extends RefCounted
const Coastline=preload("res://render/coastline.gd")
const Flowers=preload("res://render/blossoms.gd")
const Surfaces=preload("res://render/surface_maps.gd")
const Vale=preload("res://sim/vale.gd")
const BRIDGE_SCALE=(Vale.Isles.HALF_DECK+.6)/2.33
var rng=RandomNumberGenerator.new()
var noise_map
var skyline
var vault
func rangef(a,b):
 return rng.randf_range(a,b)

# Sample the actual land polygons so widening the sea leaves forest
# and ground cover density unchanged on even the outermost islands.
func land_point():
 var p=Vector2.ZERO
 for attempt in 16:
  p=Vector2(rangef(-Vale.LIMIT.x,Vale.LIMIT.x),rangef(-Vale.LIMIT.y,Vale.LIMIT.y))
  if Vale.Isles.region(p)>=0: break
 return p

func material(path):
 var m=ShaderMaterial.new()
 m.shader=load("res://render/shaders/"+path+".gdshader")
 if path=="riverstone": Surfaces.bind_maps(m,["cliff"])
 if path=="water":
  Surfaces.bind(m,"seabed","res://art/surfaces/"+Surfaces.MAPS.soil+"_diff_1k.jpg")
 if path=="meadow":
  for key in ["turf","soil","pavers"]:
   Surfaces.bind(m,key+"_diff","res://art/surfaces/"+Surfaces.MAPS[key]+"_diff_1k.jpg")
  Surfaces.bind(m,"ground_normals",Surfaces.GROUND_NORMALS)
  Surfaces.bind(m,"sward","res://art/surfaces/sward.png")
 if path in ["meadow","horizon","water"]:
  m.set_shader_parameter("vault",vault)
  m.set_shader_parameter("skyline",skyline)
 if path not in ["field","horizon"]: m.set_shader_parameter("noise_map",noise_map)
 return m

func _init():
 rng.seed=117
 skyline=Surfaces.read("res://art/surfaces/horizon.png")
 vault=Surfaces.read("res://art/surfaces/kloofendal_48d_partly_cloudy_puresky_2k.hdr")
 var noise=FastNoiseLite.new()
 noise.frequency=.051
 noise.fractal_octaves=5
 noise_map=ImageTexture.create_from_image(make_noise(noise))

func setup(world):
 var env=Environment.new()
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 env.sky.sky_material=material("horizon")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("b7c8e2")
 env.ambient_light_energy=.63
 env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
 env.fog_enabled=true
 env.fog_light_color=Color("a0b8cc")
 env.fog_density=.009
 env.fog_sky_affect=0.
 env.fog_mode=Environment.FOG_MODE_DEPTH
 env.fog_depth_begin=8
 env.fog_depth_curve=1.39
 world.cam.environment=env
 var sun=DirectionalLight3D.new()
 world.add_child(sun)
 world.sun=sun
 sun.rotation_degrees=Vector3(-29,-50,0)
 world.formation.contact_material.set_shader_parameter("sun_ray",-sun.basis.z)
 sun.light_color=Color("ffe4c8")
 sun.light_energy=.86
 sun.shadow_enabled=true
 sun.shadow_bias=.045
 sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
 sun.directional_shadow_split_1=.38
 sun.directional_shadow_max_distance=82
 sun.directional_shadow_blend_splits=true
 var ground=world.mesh_node(land_mesh(),Vector3.ZERO)
 world.add_child(world.extras)
 world.ground=ground
 world.meadow=material("meadow")
 ground.material_override=world.meadow
 world.low_meadow=ShaderMaterial.new()
 world.low_meadow.shader=preload("res://render/shaders/low_ground.gdshader")
 world.low_meadow.set_shader_parameter("noise_map",noise_map)
 for name in ["turf_diff","soil_diff","pavers_diff"]:
  Surfaces.bind(world.low_meadow,name,"res://art/surfaces/"+Surfaces.MAPS[name.trim_suffix("_diff")]+"_diff_1k.jpg")
 var paths=ImageTexture.create_from_image(Vale.Roads.bake())
 for ground_material in [world.meadow,world.low_meadow]:
  ground_material.set_shader_parameter("trails",paths)
  ground_material.set_shader_parameter("city_offset",Vale.Isles.OFFSET)
 var sea=world.mesh_node(sheet(Vale.EXTENT+Vector2.ONE*720.),Vector3.DOWN*.75)
 sea.material_override=material("water")
 world.ocean=sea.material_override
 world.ocean.set_shader_parameter("map_extent",Vale.EXTENT)
 for paint in [world.meadow,world.ocean,world.low_meadow]:
  Surfaces.bind(paint,"watershed","res://art/surfaces/watershed.png")
 sea.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 ground.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var scenery={}
 highlands(world)
 Coastline.new().build(world,self)
 for span in Vale.Isles.SPANS:
  var start=Vector2(span[2],span[3])
  var end=Vector2(span[4],span[5])
  var length=start.distance_to(end)
  var dir=start.direction_to(end)
  var yaw=-dir.angle()
  var road=world.block(world.pos((start+end)*.5,-.31),Vector3(length,.64,Vale.Isles.HALF_DECK*2.),Color("544c42"))
  road.rotation.y=yaw
  var count=maxi(1,roundi(length/10.))
  # Keep the lamp columns outside the walkable mask, including its pixel edges.
  var size=Vector3(length/count/world.kit.bridge2.get_aabb().size.x,1.,BRIDGE_SCALE)
  for i in count:
   var p=start+dir*(length*(i+.5)/count)
   add_scenery(scenery,"bridge2",world.pos(p),size,yaw)
 for i in 119:
  var center=land_point()
  if Vale.Isles.region(center) not in [0,3,4,5] or center.length()<95.: continue
  for j in 8:
   var p=center+Vector2.from_angle(j*2.4)*sqrt(j)*2.4
   if Vale.Isles.region(p)>=0 and not Vale.Isles.bridge(p) and not Vale.Roads.on_trail(p):
    var kind="autumn2" if i%7==1 else ("young_fir" if j%3==0 or i%4==1 else "grove2")
    add_scenery(scenery,kind,world.pos(p,-.22),Vector3.ONE*rangef(.52,1.27),rangef(-PI,PI))
 # A windbreak around each outer town. Leave the roads, shrine and
 # tower approaches open and keep the canopy away from the curtain.
 for side in [-1,1]:
  for j in 42:
   var angle=j*2.4
   var p=-Vale.Isles.TOWN+Vector2.from_angle(angle)*rangef(24.,46.)
   if absf(p.y+Vale.Isles.TOWN.y)<16. or Vale.Isles.region(p*side)<0 or Vale.Roads.on_trail(p*side): continue
   var kind=["young_fir","grove2","autumn2","young_fir"][j%4]
   add_scenery(scenery,kind,world.pos(p*side,-.2),Vector3.ONE*rangef(.43,1.05),angle)
 for side in [-1,1]:
  preload("res://render/standards.gd").build(world,side,noise_map)
  preload("res://render/ramparts.gd").new().build(world,side)
 # The open centre of the front curtain is occupied by the gate tower.
 for side in [-1,1]:
  for z in [-6,6]:
   add_scenery(scenery,"curtain2",Vector3(74*side,-.2,z),Vector3.ONE,-side*PI*.5)
  for z in [-6,0,6]:
   add_scenery(scenery,"curtain2",Vector3(98*side,-.2,z),Vector3.ONE,side*PI*.5)
  for x in [77,83,89,95]:
   for z in [-9,9]:
    add_scenery(scenery,"curtain2",Vector3(x*side,-.2,z),Vector3.ONE,PI if z<0 else 0.)
 for mesh_name in scenery:
  for transforms in scenery[mesh_name].values():
   var batch=MultiMesh.new()
   batch.transform_format=MultiMesh.TRANSFORM_3D
   batch.mesh=world.kit[mesh_name]
   batch.instance_count=transforms.size()
   for i in transforms.size(): batch.set_instance_transform(i,transforms[i])
   var node=MultiMeshInstance3D.new()
   node.multimesh=batch
   # Distant backdrops sit beyond the playable boundary.
   if mesh_name in ["autumn2","grove2","young_fir"]:
    node.visibility_range_end=160.
   if mesh_name in ["curtain2","bridge2"]: world.add_child(node)
   else: world.extras.add_child(node)
 crossings(world)
 scree(world)
 decorate(world)
 falling_leaves(world)
 world.add_child(world.grasses)
 world.pasture.build(paths,noise_map)
 world.cover_materials=[world.meadow,world.pasture.paint,world.blade_material]
 Surfaces.bind(world.pasture.paint,"watershed","res://art/surfaces/watershed.png")
 world.grasses.add_child(world.pasture)
 world.grasses.add_child(world.pasture.distant)
 tussocks(world)
 undergrowth(world)
 # Share the existing R8 grass mask with scattered stems and ferns.
 # River reeds and spring plants have their own field materials.
 for paint in world.cover_materials:
  if paint.shader==preload("res://render/shaders/field.gdshader"):
   paint.set_shader_parameter("land_scatter",true)
   paint.set_shader_parameter("plots",world.pasture.paint.get_shader_parameter("surface"))
 waysides(world)
 preload("res://render/verge.gd").new().build(world,self)

# Avoid sending map-wide triangles through the near plane on the GL renderer.
# Keep each sheet indexed in one draw, including the continuous fog UVs.
# Both layers divide evenly along each axis, avoiding cumulative vertex drift.
const CELL=Vector2(16.,12.)
const MAX_EDGE=24.

static func sheet(extent:Vector2):
 var plane=PlaneMesh.new()
 plane.size=extent
 plane.subdivide_width=ceili(extent.x/CELL.x)-1
 plane.subdivide_depth=ceili(extent.y/CELL.y)-1
 return plane

# Longest-edge bisection splits shared edges at the same dyadic midpoints
# regardless of winding. No terrain sampling or shoreline changes.
static func triangle(surface,a:Vector3,b:Vector3,c:Vector3):
 var ab=a.distance_squared_to(b)
 var bc=b.distance_squared_to(c)
 var ca=c.distance_squared_to(a)
 if maxf(ab,maxf(bc,ca))<=MAX_EDGE*MAX_EDGE:
  surface.add_vertex(a)
  surface.add_vertex(b)
  surface.add_vertex(c)
  return
 if bc>=ab and bc>=ca:
  split_edge(surface,b,c,a)
 elif ca>=ab:
  split_edge(surface,c,a,b)
 else:
  split_edge(surface,a,b,c)

static func split_edge(surface,a,b,c):
 var mid=(a+b)*.5
 triangle(surface,a,mid,c)
 triangle(surface,mid,b,c)

static func land_mesh():
 Vale.Isles.bake()
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for poly in Vale.Isles.polygons:
  var indices=Geometry2D.triangulate_polygon(poly)
  surface.set_normal(Vector3.UP)
  for j in range(0,indices.size(),3):
   var p=poly[indices[j]]
   var q=poly[indices[j+1]]
   var r=poly[indices[j+2]]
   triangle(surface,Vector3(p.x,0,p.y),Vector3(q.x,0,q.y),Vector3(r.x,0,r.y))
  for i in poly.size():
   var a=Vector3(poly[i-1].x,0,poly[i-1].y)
   var b=Vector3(poly[i].x,0,poly[i].y)
   var normal=Vector3.UP.cross(b-a).normalized()
   var slope=normal*.85+Vector3.DOWN*1.2
   surface.set_normal((normal+Vector3.UP*.7).normalized())
   triangle(surface,b,a,a+slope)
   triangle(surface,b,a+slope,b+slope)
 surface.index()
 return surface.commit()

# Group nearby scenery only, so the camera can still cull distant chunks.
func place_clusters(parent,groups,mesh,reach):
 for group in groups.values():
  var multimesh=MultiMesh.new()
  multimesh.transform_format=MultiMesh.TRANSFORM_3D
  multimesh.mesh=mesh
  multimesh.instance_count=group.size()
  for i in group.size(): multimesh.set_instance_transform(i,group[i])
  var node=MultiMeshInstance3D.new()
  node.multimesh=multimesh
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  node.visibility_range_end=reach
  node.visibility_range_end_margin=4.
  parent.add_child(node)

func add_scenery(groups,key,p,size,angle):
 if key=="curtain2": p-=Vale.Isles.CITY_SHIFT*signf(p.x)
 var cell=Vector2i((Vector2(p.x,p.z)/24.).floor())
 if not groups.has(key): groups[key]={}
 if not groups[key].has(cell): groups[key][cell]=[]
 groups[key][cell].append(Transform3D(Basis(Vector3.UP,angle)*Basis.from_scale(size),p))

# Mountain wall behind the continental den.
func highlands(world):
 var rock=material("ridge")
 world.range_map=Surfaces.read("res://art/surfaces/vale_range.png")
 rock.set_shader_parameter("relief_map",world.range_map)
 Surfaces.bind_maps(rock,["cliff"])
 Surfaces.bind(rock,"deposits","res://art/surfaces/cirque.png")
 var distant=ShaderMaterial.new()
 distant.shader=preload("res://render/shaders/ridge_low.gdshader")
 distant.set_shader_parameter("relief_map",world.range_map)
 # Independent patches cull the ranges behind the player. The den gets
 # finer sampling without tessellating the empty valley floor.
 for tile in [Rect2(-22,-68,44,22)]:
  var step=.15
  world.ranges.append(mountain_patch(world,tile,step,rock))
  world.low_ranges.append(mountain_patch(world,tile,.96,distant))

func mountain_patch(world,tile,step,rock):
 var mesh=PlaneMesh.new()
 mesh.size=tile.size
 mesh.subdivide_width=ceili(tile.size.x/step)
 mesh.subdivide_depth=ceili(tile.size.y/step)
 mesh.material=rock
 var node=world.mesh_node(mesh,world.pos(tile.get_center()))
 node.custom_aabb=AABB(Vector3(-tile.size.x*.5,-2.,-tile.size.y*.5),Vector3(tile.size.x,116.,tile.size.y))
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 return node

# Keep a flat walking face on the ford. Loose scree tapers to a smaller,
# tilted crown. Both use the same random draws so other foliage stays put.
func stone(surf,p,width,depth,height,angle,slab=false,small=false,embedded=false,froth=null):
 var rim=[]
 var top=[]
 var tint=rangef(.07,.97)
 surf.set_color(Color(tint,tint,tint))
 var tilt=Vector3(width*.17,0,depth*.09).rotated(Vector3.UP,angle)
 for i in 12:
  var a=TAU*i/12.+rangef(-.136,.136)
  var d=Vector3(cos(a)*width,0,sin(a)*depth)
  var fracture=1.+.092*sin(a*3.+angle)+.052*cos(a*5.+tint*7.)
  d=d.rotated(Vector3.UP,angle)*rangef(.9,1.08)*fracture
  rim.append(p+d-Vector3.UP*.025)
  var radius=rangef(.73,.93) if slab else rangef(.38,.78)
  # A broad ramp of embedded soil under the exposed cap keeps a shoe
  # straddling the lip from sinking through a near-vertical rock edge.
  if embedded: radius=minf(radius,.39+.17*radius)
  var lift=rangef(.67,.98)+(.09 if slab else .28)*sin(a+angle)
  top.append(p+d*radius+tilt*.55+Vector3.UP*height*lift)
 if froth and absf(p.x-Vale.river_x(p.z))<Vale.RIVER_WIDTH+width:
  # Intersect the slab sides with the surface so the current separates
  # around each actual rock, including irregular edges and shoulders.
  var points=PackedVector3Array()
  var coords=PackedVector2Array()
  for i in 12:
   var point=rim[i].lerp(top[i],(.007-rim[i].y)/(top[i].y-rim[i].y))
   var dir=Vector3(point.x-p.x,0.,point.z-p.z).normalized()
   var lee=maxf(0.,-dir.z)
   var extent=.085+.134*lee+.067*tint
   coords.append(Vector2(0.,dir.z))
   points.append(point-dir*.024)
   coords.append(Vector2(1.,dir.z))
   points.append(point+dir*extent-Vector3.BACK*.095*lee)
  froth.set_normal(Vector3.UP)
  for i in 12:
   var a=2*i
   var b=2*((i+1)%12)
   for index in [a,a+1,b,b,a+1,b+1]:
    froth.set_uv(coords[index])
    froth.add_vertex(points[index])
 # Bevel large fragments with an uneven shoulder. Keep the smallest
 # stones inexpensive, preserving the RNG stream used by the riverbanks.
 var apex=p+tilt+Vector3.UP*height*(.84+.11*tint)
 var ledges=PackedVector3Array()
 if width>.43 and not slab:
  for i in 12:
   var d=rim[i]-p
   var edge=.73+.21*sin(angle*1.8+i*1.047)
   var belt=p+tilt*.36+d*edge+Vector3.UP*height*(.37+.1*cos(i*.53+angle))
   ledges.append(belt.lerp(top[i],.14))
 # Tiny roadside gravel only needs six sides. Keep the same samples
 # so this simplification never changes the locations of other props.
 var stride=2 if small else 1
 for i in range(0,12,stride):
  var j=(i+stride)%12
  var lo=ledges if not ledges.is_empty() else rim
  for vertex in [apex,top[i],top[j],top[i],lo[i],lo[j],top[i],lo[j],top[j]]:
   surf.add_vertex(vertex)
  if not ledges.is_empty():
   for vertex in [lo[i],rim[i],rim[j],lo[i],rim[j],lo[j]]: surf.add_vertex(vertex)

# Flat, fractured plates follow the bedrock. The downward bevel breaks
# the rim into steps without a vertical wall across a planting foot.
func outcrop(s,center,along,width,depth,rise):
 var across=along.cross(Vector3.UP)
 # Split a bed along two intersecting joints. Offset the opposing
 # ends independently so adjacent exposures do not share a silhouette.
 var top=PackedVector3Array()
 var base=PackedVector3Array()
 var tone=rangef(.16,.91)
 var slope=rangef(-.35,.35)
 var count=rng.randi_range(5,8)
 var skew=rangef(-.38,.38)
 var twist=rangef(0.,TAU)
 for i in count:
  var a=twist+(i+rangef(-.23,.23))*TAU/count
  var q=Vector2(cos(a),sin(a))
  q/=maxf(absf(q.x),absf(q.y))*.47+.53
  q.x+=skew*q.y
  var d=(along*q.x*width+across*q.y*depth)*rangef(.84,1.13)
  base.append(center+d-Vector3.UP*.038)
  top.append(center+d*rangef(.47,.65)+Vector3.UP*rise*(rangef(.70,.98)+slope*q.x-.18*q.y))
 for i in count:
  var j=(i+1)%count
  s.set_color(Color(tone,0.,.36))
  for v in [top[i],base[i],base[j],top[i],base[j],top[j]]: s.add_vertex(v)
  s.set_color(Color(tone,0.,.94))
  if i>0 and i<count-1:
   for v in [top[0],top[i],top[j]]: s.add_vertex(v)

# Broken talus sheds from the same bed in groups. Five triangles per
# stone keep this detail inside the shared fragment mesh.
func summit_chip(s,center,extent,angle):
 var rim=PackedVector3Array()
 var tint=rangef(.12,.98)
 var rise=minf(.065,extent*rangef(.34,.67))
 var apex=center+Vector3(.22*extent,rise,-.12*extent)
 s.set_color(Color(tint,1.,0.))
 for i in 5:
  var a=TAU*i/5.+rangef(-.21,.21)
  var edge=Vector3(cos(a),0.,sin(a)*.71).rotated(Vector3.UP,angle)
  rim.append(center+edge*extent*rangef(.84,1.19)-Vector3.UP*.011)
 for i in 5:
  for corner in [apex,rim[i],rim[(i+1)%5]]: s.add_vertex(corner)

func summit_fragments():
 # One shared draw for both spell sites. Keep fragments small and
 # concentrated near the foot of the slope, away from the crown.
 var before=rng.state
 rng.seed=2946
 var s=SurfaceTool.new()
 s.begin(Mesh.PRIMITIVE_TRIANGLES)
 s.set_smooth_group(-1)
 var radius=preload("res://sim/arcana.gd").RANGE
 # Low shelves follow the contour. Keep the exposed lips below a hoof
 # and leave breaks between beds for soil and intact road sections.
 for i in 15:
  var azimuth=TAU*i/15.+rangef(-.12,.12)
  var outward=Vector3(cos(azimuth),0.,sin(azimuth))
  var centerline=outward*radius*rangef(.5,.78)
  var tangent=outward.cross(Vector3.UP)
  for j in 3:
   var base=centerline+tangent*rangef(-.78,.78)+outward*(.34*j)
   var extent=rangef(.48,1.13)*(1.-.16*j)
   stone(s,base,extent,rangef(.28,.49),rangef(.105,.212),PI*.5-azimuth,true,false,true)
 for i in 28:
  var a=i*2.4
  var ray=Vector3(cos(a),0.,sin(a))
  var center=ray*radius*rangef(.53,.92)
  for j in 7:
   var width=rangef(.29,.59) if j==0 else rangef(.068,.23)
   var p=center+ray*rangef(-.6,.85)+ray.cross(Vector3.UP)*rangef(-.55,.55)
   var height=width*rangef(.24,.51)
   stone(s,p,width,width*1.36,height,a,false,j>0,true)
 # Strata run across the hill rather than tracing its circular outline.
 # Each bed ends at a different place and sheds chips down its exposed edge.
 var along=Vector3(.87,0.,.493).normalized()
 var across=along.cross(Vector3.UP)
 for i in 13:
  var drift=rangef(-1.34,1.34)
  var z=(i-6)*1.42+rangef(-.34,.34)
  for j in 9:
   var x=(j-4)*2.06+drift+rangef(-.49,.49)
   var center=along*x+across*(z+rangef(-.46,.46))
   var distance=center.length()
   if distance<2.6 or distance>9.55 or rng.randf()<.22: continue
   var axis=along.rotated(Vector3.UP,rangef(-.29,.29))
   var w=rangef(.64,1.67)
   var depth=rangef(.38,.81)
   outcrop(s,center,axis,w,depth,rangef(.11,.166))
   var chip=center+across*(depth*.84)+axis*rangef(-.47,.47)
   outcrop(s,chip,axis,w*.56,depth*.51,rangef(.047,.088))
 for i in 56:
  var angle=i*2.4
  var ray=Vector3(cos(angle),0.,sin(angle))
  var band=rangef(8.6,10.31) if i%3==0 else rangef(3.6,8.4)
  # Scatter some of the same chip budget over the crown. Without
  # these broken edges the shallow bench reads as a smooth dome.
  if i%3==1: band=.38+(band-3.6)*.69
  var foot=ray*band
  for j in 5:
   var point=foot+ray*rangef(-.27,.39)+ray.cross(Vector3.UP)*rangef(-.5,.5)
   summit_chip(s,point,rangef(.078,.216)*(1.-.12*j),angle+rangef(-.63,.63))
 s.generate_normals()
 s.index()
 rng.state=before
 return s.commit()

func scree(world):
 var previous=rng.state
 rng.seed=730
 var surf=SurfaceTool.new()
 surf.begin(Mesh.PRIMITIVE_TRIANGLES)
 var basalt=material("riverstone")
 basalt.set_shader_parameter("basalt",true)
 surf.set_material(basalt)
 surf.set_smooth_group(-1)
 # Fractured talus follows the two non-walkable spurs. Stack smaller
 # fragments over broad bases, with sparse trees rooted in the seams.
 var trees={}
 for i in 96:
  var x=rangef(-20.5,20.5)
  var toe=-56.+8.*maxf(0.,1.-absf(absf(x)-15.)/5.)
  var spur=smoothstep(8.,16.,absf(x))
  var r=rangef(.38,1.22)
  var base=Vector3(x,-.076,toe-r*.86)
  var height=r*(1.1+spur*2.7)*rangef(.65,1.29)*(.81+.26*sin(x*.68))
  stone(surf,base,r*1.45,r,height,x)
  for j in 5:
   var size=rangef(.093,.49)
   var p=base+Vector3(rangef(-1.,1.),0.,r*rangef(.32,1.24))
   stone(surf,p,size,size*1.27,size*rangef(.72,1.67),x+j)
  if spur>.14 and i%3==0:
   var root=base+Vector3(0.,-.14,r*.72)
   add_scenery(trees,"young_fir",root,Vector3.ONE*rangef(.38,.86),x)
 for group in trees.values():
  place_clusters(world.extras,group,world.kit.spruce1,116.)
 for i in 910:
  var angle=rangef(0.,TAU)
  var p=Vector3(cos(angle)*rangef(8.,17.),0,-46.+sin(angle)*rangef(8.,15.))
  var size=rangef(.034,.21)
  if i<410:
   p.x=rangef(-31.,31.)
   p.z=-60.+3.3*smoothstep(21.,0.,absf(p.x))+rangef(-2.7,1.15)
   size=rangef(.12,.81)*(.82+.49*cos(.54*p.x))
  # Exposed rubble lies along the strata instead of standing on end.
  stone(surf,p,size,size*rangef(.57,1.4),size*rangef(.24,.82),angle)
 surf.generate_normals()
 var node=world.mesh_node(surf.commit(),Vector3.ZERO,world.extras)
 node.visibility_range_end=74.
 rng.state=previous

func crossings(world):
 world.mesh_node(world.kit.bridge2,Vector3.ZERO)
 var glow=QuadMesh.new()
 glow.size=Vector2(2.35,2.35)
 glow.material=ShaderMaterial.new()
 glow.material.shader=preload("res://render/shaders/lantern.gdshader")
 for x in [-2.09,2.09]:
  for z in [-2.67,2.67]:
   var light=world.mesh_node(glow,Vector3(x,1.89,z))
   light.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var surf=SurfaceTool.new()
 surf.begin(Mesh.PRIMITIVE_TRIANGLES)
 surf.set_material(material("riverstone"))
 var froth=SurfaceTool.new()
 froth.begin(Mesh.PRIMITIVE_TRIANGLES)
 froth.set_material(material("ford_foam"))
 surf.set_smooth_group(-1)
 for side in [-1,1]:
  # Retain the bank scatter sequence and keep the crossing inside its lane.
  for j in range(-4,5):
   for row in [-1,0,1]:
    var wave=sin(j*2.36+row*4.+side)
    var p=Vector3(j*.85+.24*row+.08*wave,0,side*15.+row*1.51+.22*sin(j*1.5+row))
    stone(surf,p,.489+.078*wave,.808+.124*cos(j+row),rangef(.078,.159),.51*wave,true,false,false,froth)
  var previous=rng.state
  for edge in [-1,1]:
   for i in 28:
    var size=rangef(.084,.31)
    var edge_pos=Vector3(rangef(-3.43,3.43),0,side*15.+edge*rangef(2.06,2.81))
    stone(surf,edge_pos,size,size*1.14,size*.47,i,false,false,false,froth)
  rng.state=previous
  for j in 330:
   var z=rangef(-60.,60.)
   if z< -32. or Vale.crossing(z): continue
   var center=Vector3(Vale.river_x(z)+side*rangef(2.14,2.9),0,z)
   var radius=rangef(.055,.235)
   stone(surf,center,radius,radius*1.24,radius*.73,j)
 surf.generate_normals()
 world.mesh_node(surf.commit(),Vector3.ZERO)
 froth.index()
 var whitewater=world.mesh_node(froth.commit(),Vector3.ZERO,world.extras)
 whitewater.name="FordFoam"
 whitewater.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 whitewater.visibility_range_end=76.

func make_noise(noise):
 var im=noise.get_seamless_image(512,512,false,false,.15)
 im.generate_mipmaps()
 return im

func blades(paint,aquatic=false):
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 surface.set_material(paint)
 if aquatic:
  paint.set_shader_parameter("aquatic",true)
  surface.set_uv(Vector2(2.,2.))
 return surface

const PATCH_BUDGET=600

func decorate(world):
 var patches={}
 var density={}
 var paint=material("field")
 world.blade_material=paint
 for autumn in [false,true]:
  world.litter.append(preload("res://render/woodland.gd").new().build(paint,autumn))
 for j in 39500:
  var p=Vector3(rangef(-105.,105.),.007,rangef(-60.,60.))
  if j>=18000: p=world.pos(land_point(),.007)
  if Vale.Isles.region(Vector2(p.x,p.z))<0 or Vale.Roads.on_trail(Vector2(p.x,p.z)): continue
  var town=(Vector2(p.x,p.z)+Vale.Isles.TOWN*signf(p.x)).length()
  if Vector2(p.x,p.z+46.).length()<12.: continue
  if absf(p.x-Vale.river_x(p.z))<2.78: continue
  var cell=Vector2i(floori(p.x/24.),floori(p.z/24.))
  if not patches.has(cell): patches[cell]=blades(paint)
  var surf=patches[cell]
  var road=(abs(p.z)<2.8 and abs(p.x)<88.) or (absf(p.x)<69. and absf(absf(p.z)-Vale.trail_z(p.x))<1.7)
  if town<9.6 or road:
   if rng.randf()>.14 or town<4: continue
   density[cell]=density.get(cell,0)+1
   var leaf=Color("9f592e") if j%2 else Color("b1843c")
   var tangent=Vector3.RIGHT.rotated(Vector3.UP,j*2.4)*.053
   var wing=Vector3(-tangent.z,.009,tangent.x)*.56
   sprig(surf,p,wing,tangent,leaf,leaf.lightened(.15))
   sprig(surf,p,wing,-tangent,leaf,leaf.darkened(.23))
   continue
  density[cell]=density.get(cell,0)+1
  var bloom=j%21==0
  var green=Color("93ab40") if j%3 else Color("65863f")
  for k in (9 if bloom else 5):
   var a=rangef(0,TAU)
   var d=Vector3(cos(a),0,sin(a))
   var root=p+d*rangef(.01,.32)
   var h=rangef(.065,.315)
   var tip=Vector3.UP*h+d*.089
   sprig(surf,root,Vector3(-d.z,0,d.x)*.014,tip,Color("374326"),green)
   if bloom:
    # Use a quotient here. Every bloom index is already a multiple of three.
    if (j/21)%3==2:
     if k%3==0: Flowers.spikes(surf,root,d,.58+h*1.76)
    elif k%2==0:
     var hue=Color("fff6de") if (j/21)%3 else Color("ffad18")
     Flowers.flower(surf,root+tip,.054,hue,a)
 # Drop the sparsest shoreline fragments first. Keep the same 24 m culling
 # cells and random sequence as the coastline grows.
 var cells=density.keys()
 if cells.size()>PATCH_BUDGET:
  cells.sort_custom(func(a,b): return density[a]>density[b] if density[a]!=density[b] else a<b)
  cells.resize(PATCH_BUDGET)
 for cell in cells:
  var node=world.mesh_node(patches[cell].commit(),Vector3.ZERO,world.extras)
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  world.ground_cover.append(node)
 var reeds=material("field")
 reeds.set_shader_parameter("fade_end",160.)
 reeds.set_shader_parameter("riverbank",true)
 var banks={}
 world.kit.spring_bank=spring_plants()
 river_plants(banks,reeds)
 for bank in banks.values():
  var field=world.mesh_node(bank.commit(),Vector3.ZERO,world.extras)
  field.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  field.add_to_group("riverbank")

func sprig(surf,p,w,tip,c,d):
 surf.set_color(c)
 surf.add_vertex(p-w)
 surf.add_vertex(p+w)
 surf.set_color(d)
 surf.add_vertex(p+tip)

# Reeds and lilies stay visible even at strategic zoom.
func river_plants(banks,reeds):
 for side in [-1,1]:
  for j in 95:
   var z=rangef(-59.,59.)
   if z< -32. or absf(z)<3.65 or absf(absf(z)-15.)<3.8: continue
   var patch=floori((z+32.)/24.)
   if not banks.has(patch): banks[patch]=blades(reeds,true)
   var surf=banks[patch]
   var bank=Vector3(Vale.river_x(z)+side*rangef(2.36,2.95),.014,z)
   for blade in 17:
    var a=rangef(0.,TAU)
    var d=Vector3(cos(a),0,sin(a))
    var root=bank+d*rangef(.04,.31)
    var w=Vector3(-d.z,0,d.x)
    var tip=d*.17+Vector3.UP*rangef(.31,.77)
    Flowers.reed(surf,root,d,w,tip)
    if blade%7==0:
     var stem=Vector3.UP*rangef(.58,.8)+d*.08
     Flowers.rush(surf,root,stem,w,d)
    elif blade%6==0 and j%2: Flowers.spikes(surf,root,d,1.32)
   if j%3: continue
   for pad in 4:
    var p=bank+Vector3(-side*rangef(.65,1.4),.002*pad-.009,rangef(-.51,.51))
    var radius=rangef(.11,.24)
    lily(surf,p,radius,pad)

func lily(surf,p,radius,index):
 # Separate the notch of each pad from its neighbour, leaving
 # curled edges at the waterline. UVs are local to each leaf.
 var color=Color("366c49") if index%2 else Color("709045")
 var turn=p.x*3.2+index*2.4+p.z
 for i in 23:
  surf.set_uv(Vector2.ZERO)
  surf.set_color(color.darkened(.19))
  surf.add_vertex(p)
  for j in [i,i+1]:
   var angle=turn+j*TAU/24.
   var radial=1.+.061*sin(angle*3.+turn)+.041*cos(angle*5.)
   var rim=Vector2(cos(angle),sin(angle))
   var curl=.044+.024*sin(angle*4.+p.z*3.)+.038*cos(angle+turn)
   surf.set_uv(rim)
   surf.set_color(color.lightened(.054+.042*cos(angle)))
   surf.add_vertex(p+Vector3(rim.x*radial,curl,rim.y*.88*radial)*radius)
 surf.set_uv(Vector2(2.,2.))
 if index==0:
  Flowers.flower(surf,p+Vector3.UP*.009,.126,Color("f795ae"),p.z)
  Flowers.flower(surf,p+Vector3.UP*.051,.079,Color("fff1da"),p.z+.52)

# One mesh shared by all sources. Never consume the landscape placement RNG.
func spring_plants():
 var paint=material("field")
 paint.set_shader_parameter("fade_end",48.)
 var surf=blades(paint,true)
 for cluster in [0.,1.13,2.47,3.87,4.26]:
  for j in 14:
   var a=cluster+sin(7.33*j)*.135
   var d=Vector3(cos(a),0,sin(a))
   var root=d*(1.29+.19*cos(4.33*j))+Vector3.UP*.025
   var outward=d.rotated(Vector3.UP,2.4*j)
   var w=outward.cross(Vector3.UP)
   var tip=Vector3.UP*(.43+.23*sin(j*1.6+cluster))
   Flowers.reed(surf,root,outward,w,tip)
   if j%6==0: Flowers.rush(surf,root,tip+outward*.098,w,outward)
 # A fringe of wet gravel interrupts the straight waterline of
 # the large rim rocks. Share the spring patch and its distance cull.
 var previous=rng.state
 rng.seed=9783
 surf.set_uv(Vector2(3.,3.))
 for i in 17:
  var angle=i*2.4
  var d=Vector3(cos(angle),0.,sin(angle))
  var tangent=d.cross(Vector3.UP)
  var center=d*rangef(1.23,1.46)
  for j in 5:
   var point=center+tangent*rangef(-.19,.19)+d*rangef(-.1,.1)
   var width=rangef(.058,.146)
   stone(surf,point+Vector3.UP*.018,width,width*.73,rangef(.04,.113),angle,false,true)
 rng.state=previous
 surf.set_uv(Vector2(2.,2.))
 # Break up the exposed outer rock ring with small sedge stands.
 # Use fixed offsets so spawning the bank does not perturb terrain RNG.
 for i in 11:
  var angle=i*2.4
  var outward=Vector3(cos(angle),0.,sin(angle))
  var tangent=outward.cross(Vector3.UP)
  for j in 9:
   var d=outward.rotated(Vector3.UP,j*1.91)
   var root=outward*(2.03+.18*sin(3.8*i+4.7*j))+tangent*(j-4)*.044
   var tip=Vector3.UP*(.26+.18*sin(j*1.3+i))
   Flowers.reed(surf,root,d,d.cross(Vector3.UP),tip)
 for j in 7:
  var angle=(.24 if j<4 else 3.63)+.31*(j%4)
  var p=Vector3(cos(angle),0,sin(angle))*(.88+.25*cos(j*3.))
  lily(surf,p+Vector3.UP*(.046+.003*(j%3)),.17+.039*sin(j*1.7),j%4)
 return surf.commit()

func falling_leaves(world):
 var leaf=SurfaceTool.new()
 leaf.begin(Mesh.PRIMITIVE_TRIANGLES)
 var shader=ShaderMaterial.new()
 shader.shader=preload("res://render/shaders/drift.gdshader")
 leaf.set_material(shader)
 for side in [-1,1]:
  var first=Vector3(-.081,0,0)
  var root=Vector3(-.031,.024*side,.01)
  var peak=Vector3(.016,.038*side,.016)
  var tip=Vector3(.079,0,0)
  for p in [first,root,Vector3.ZERO,root,peak,Vector3.ZERO,peak,tip,Vector3.ZERO]:
   leaf.add_vertex(p)
 var cloud=MultiMesh.new()
 cloud.transform_format=MultiMesh.TRANSFORM_3D
 cloud.use_custom_data=true
 cloud.mesh=leaf.commit()
 cloud.instance_count=185
 for i in cloud.instance_count:
  var p=Vector3(rangef(-104,104),0,rangef(-60,60))
  cloud.set_instance_transform(i,Transform3D(Basis.IDENTITY,p))
  cloud.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),0.))
 var motes=MultiMeshInstance3D.new()
 motes.multimesh=cloud
 motes.extra_cull_margin=6.
 motes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 world.add_child(motes)
 world.leaves=motes

# Spatially batch meadow patches so the ground camera culls distant grass.
func tussocks(world):
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var paint=material("field")
 world.cover_materials.append(paint)
 paint.set_shader_parameter("fade_end",28.)
 surface.set_material(paint)
 for i in 76:
  var stem=Vector3(rangef(-.65,.65),0,rangef(-.65,.65))
  var dir=Vector3.FORWARD.rotated(Vector3.UP,rangef(0,TAU))
  var h=rangef(.095,.37)
  var tip=Vector3.UP*h+dir*h*rangef(.21,.81)
  var w=Vector3(-dir.z,0,dir.x)*rangef(.007,.019)
  var color=Color("718035").lerp(Color("b3a867"),rangef(.01,.76))
  # Keep most of the distant fill cheap. Bend the long foreground blades.
  if h>.24:
   var knee=stem+tip*.58-dir*h*.16
   Flowers.strip(surface,stem,w*.59,knee,w*.54,Color("46562c"),color.darkened(.21))
   sprig(surface,knee,w*.54,stem+tip-knee,color.darkened(.21),color)
  else:
   sprig(surface,stem,w*.67,tip,Color("4b5e31"),color)
 var tuft=surface.commit()
 var bloom=blades(paint)
 for i in 12:
  var root=Vector3(rangef(-.57,.57),0,rangef(-.57,.57))
  var tip=Vector3(rangef(-.15,.15),rangef(.18,.49),rangef(-.15,.15))
  sprig(bloom,root,Vector3(.012,0,.01),tip,Color("47512e"),Color("abb768"))
  Flowers.flower(bloom,root+tip,.048,Color("ffcb53") if i%4 else Color("fff2d5"),i)
 var wildflowers=bloom.commit()
 var flowers={}
 var groups={}
 var density=FastNoiseLite.new()
 density.frequency=.21
 density.seed=773
 for i in 38000:
  var p=Vector3(rangef(-105.,105.),.003,rangef(-60.,60.))
  if i>=15500: p=world.pos(land_point(),.003)
  if Vale.Isles.region(Vector2(p.x,p.z))<0 or Vale.Roads.on_trail(Vector2(p.x,p.z)) or Vale.Isles.bridge(Vector2(p.x,p.z)): continue
  var path=absf(p.z)-Vale.trail_z(p.x)
  if Vector2(p.x,p.z+46.).length()<12.: continue
  if absf(p.x-Vale.river_x(p.z))<2.75: continue
  if absf(p.z)<2.94 and absf(p.x)<88.: continue
  if absf(p.x)<69. and absf(path)<1.88: continue
  var town=(Vector2(p.x,p.z)+Vale.Isles.TOWN*signf(p.x)).abs()
  if town.x<13. and town.y<10.: continue
  if town.x<24. and town.y<11. and (town.y<2.5 or absf(town.y-9.)<1.3): continue
  var thick=smoothstep(-.41,.76,density.get_noise_2d(p.x,p.z))
  var cell=Vector2i(floori(p.x/23.),floori(p.z/23.))
  if not groups.has(cell): groups[cell]=[]
  var size=Vector3(1.,.41+thick*1.03,1.)*rangef(.61,1.14)
  var basis=Basis(Vector3.UP,rangef(0,TAU))
  var outer=absf(p.x)>75. or absf(p.z)>53.
  if outer:
   size*=Vector3(1.51,1.14,1.51)
   if thick>.47:
    for j in 3:
     var delta=Vector3(cos(j*2.1),0,sin(j*2.1))*1.16
     groups[cell].append(Transform3D(basis*Basis.from_scale(size*.87),p+delta))
   if thick>.69 and i%3==0:
    if not flowers.has(cell): flowers[cell]=[]
    flowers[cell].append(Transform3D(basis,p))
  groups[cell].append(Transform3D(basis*Basis.from_scale(size),p))
 place_clusters(world.grasses,groups,tuft,39.)
 place_clusters(world.grasses,flowers,wildflowers,39.)

# Fern clumps share one mesh per visible chunk.
func undergrowth(world):
 var s=SurfaceTool.new()
 s.begin(Mesh.PRIMITIVE_TRIANGLES)
 var paint=material("field")
 world.cover_materials.append(paint)
 s.set_material(paint)
 for i in 10:
  var dir=Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
  var side=Vector3(-dir.z,0,dir.x)
  var h=rangef(.44,.91)
  var length=rangef(.37,.79)
  var color=Color("4b622f").lerp(Color("a09346"),rng.randf())
  var prev=Vector3.ZERO
  for j in range(1,10):
   var t=j*.105
   var p=dir*length*t+Vector3.UP*h*t*(1.94-1.25*t)
   var span=sin(t*PI)*.15
   var light=color.lerp(Color("c5c56b"),t*.37)
   sprig(s,prev,side*.012,p-prev,Color("384322"),light)
   for sign_side in [-1,1]:
    var tip=side*sign_side*span+dir*.108+Vector3.UP*(.09-.12*t)
    sprig(s,p,dir*.036,tip,color.darkened(.27),light)
   prev=p
 var fern=s.commit()
 var groups={}
 for i in 1500:
  var p=Vector3(rangef(-102.,102.),.012,rangef(-59.,59.))
  if i>=550: p=world.pos(land_point(),.012)
  if i<90:
   p.z=rangef(-59.,59.)
   p.x=Vale.river_x(p.z)+(1. if i%2 else -1.)*rangef(3.17,4.6)
  if Vector2(p.x,p.z+46.).length()<12.: continue
  if Vale.Isles.region(Vector2(p.x,p.z))<0 or Vale.Roads.on_trail(Vector2(p.x,p.z)): continue
  if absf(p.z)<3.86 or absf(p.x-Vale.river_x(p.z))<3.12: continue
  if absf(absf(p.z)-Vale.trail_z(p.x))<2.58: continue
  if (Vector2(p.x,p.z)+Vale.Isles.TOWN*signf(p.x)).length()<10.7: continue
  for j in range(4):
   var q=p+Vector3(rangef(-.65,.65),0,rangef(-.65,.65))
   add_scenery(groups,"fern",q,Vector3.ONE*rangef(.49,1.28),rangef(0,TAU))
 place_clusters(world.grasses,groups.fern,fern,36.)

# The ford deck ends 4.53 m either side of the river. Bed the final
# course in the road, tapering from the deck height to the dirt.
func bridge_aprons(surface,half_span):
 var before=rng.state
 rng.seed=71353
 for side in [-1.,1.]:
  var z=-2.48
  while z<2.47:
   var next=minf(2.48,z+rangef(.24,.44))
   if next>2.28: next=2.48
   var run=rangef(.26,.51)
   var h=rangef(.052,.065)
   var edge=side*half_span
   var outer=edge+side*run
   var top=[
    Vector3(edge-side*.032,h,z+.01),Vector3(edge-side*.032,h,next-.009),
    Vector3(outer,.017,next-.024),Vector3(outer+side*rangef(-.065,.064),.012,z+.024)]
   var center=(top[0]+top[1]+top[2]+top[3])*.25
   var shade=rangef(.34,.81)
   surface.set_color(Color(shade,shade,shade))
   for j in 4:
    var a=top[j]
    var b=top[(j+1)%4]
    if side>0.:
     var tmp=a
     a=b
     b=tmp
    var c=a+(a-center)*.08
    var d=b+(b-center)*.08
    c.y=-.009
    d.y=-.009
    for point in [center,a,b,a,c,d,a,d,b]: surface.add_vertex(point)
   z=next
  for j in 24:
   var lateral=rangef(-2.65,2.65)
   var start=half_span+rangef(.32,1.15)
   var r=rangef(.019,.075)*(.71+.22*absf(lateral))
   stone(surface,Vector3(side*start,.001,lateral),r,r*.81,r*.39,j,false,true)
 rng.state=before

func waysides(world):
 var s=SurfaceTool.new()
 s.begin(Mesh.PRIMITIVE_TRIANGLES)
 var paint=material("riverstone")
 paint.set_shader_parameter("roadside",true)
 s.set_material(paint)
 s.set_smooth_group(-1)
 for i in 400:
  var x=rangef(-66.,66.)
  var side=1. if i%2 else -1.
  var z=side*(rangef(2.19,3.13) if i%5<2 else Vale.trail_z(x)+rangef(-1.89,1.89))
  if absf(x-Vale.river_x(z))<3.73 or (absf(z)<3.2 and absf(x)<5.14): continue
  for j in range(5):
   var center=Vector3(x+rangef(-.45,.45),0,z+rangef(-.34,.34))
   var r=rangef(.021,.102)
   stone(s,center,r,r*rangef(.43,1.04),r*rangef(.31,.74),i+j,false,true)
 bridge_aprons(s,world.kit.bridge2.get_aabb().size.x*.5)
 s.generate_normals()
 var gravel=world.mesh_node(s.commit(),Vector3.ZERO,world.grasses)
 gravel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
