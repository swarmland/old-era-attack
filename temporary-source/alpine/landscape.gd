extends RefCounted
const Vale=preload("res://vale.gd")
var rng=RandomNumberGenerator.new()
var noise_map
var vault
func rangef(a,b):
 return rng.randf_range(a,b)

func material(path):
 var m=ShaderMaterial.new()
 m.shader=load("res://"+path+".gdshader")
 if path=="meadow": preload("res://surface_maps.gd").bind_maps(m,["turf","soil","pavers"])
 if path in ["meadow","horizon"]: m.set_shader_parameter("vault",vault)
 if path not in ["field","horizon"]: m.set_shader_parameter("noise_map",noise_map)
 return m

func _init():
 rng.seed=117
 vault=preload("res://surface_maps.gd").read("res://art/surfaces/kloofendal_48d_partly_cloudy_puresky_2k.hdr")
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
 env.ambient_light_energy=.59
 env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
 env.fog_enabled=true
 env.fog_light_color=Color("c4d2de")
 env.fog_density=.009
 env.fog_sky_affect=0.
 env.fog_mode=Environment.FOG_MODE_DEPTH
 env.fog_depth_begin=16
 env.fog_depth_curve=1.17
 world.cam.environment=env
 var sun=DirectionalLight3D.new()
 world.add_child(sun)
 world.sun=sun
 sun.rotation_degrees=Vector3(-29,-50,0)
 sun.light_color=Color("ffdaac")
 sun.light_energy=.68
 sun.shadow_enabled=true
 sun.shadow_bias=.045
 sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
 sun.directional_shadow_split_1=.38
 sun.directional_shadow_max_distance=82
 sun.directional_shadow_blend_splits=true
 var ground=world.block(Vector3(0,-1.6,0),Vector3(212,3.2,122),Color.WHITE)
 ground.material_override=material("meadow")
 world.block(Vector3(0,-1.25,0),Vector3(450,1,450),Color.WHITE).material_override=material("water")
 var scenery={}
 highlands(world)
 for i in 310:
  var side=1 if i%2 else -1
  var p=Vector3(rangef(-106,106),-.6,rangef(60.8,65)*side)
  if i>207: p=Vector3(rangef(106.4,110)*side,-.6,rangef(-60,60))
  if absf(p.x)>106 and absf(p.z)<22.: continue
  add_scenery(scenery,"autumn2" if i%5<2 else "grove2",p,Vector3.ONE*rangef(.68,1.58),rangef(-PI,PI))
 outer_wards(scenery)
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
   world.add_child(node)
 world.mesh_node(world.kit.crags2,Vector3(0,-.2,-63.))
 crossings(world)
 decorate(world)
 falling_leaves(world)
 foothills(world)
 world.add_child(world.grasses)
 tussocks(world)
 undergrowth(world)
 waysides(world)

# All facades sit beyond the map edge. A dedicated seed keeps gameplay
# vegetation and the two mirrored town silhouettes independent of batching.
func outer_wards(groups):
 var layout=RandomNumberGenerator.new()
 for side in [-1,1]:
  layout.seed=241
  var yaw=-side*PI*.5
  for bay in range(-4,5):
   add_scenery(groups,"curtain2",Vector3(side*107.6,-.52,bay*6.),Vector3.ONE,yaw)
  for row in 3:
   for i in range(-5,6):
    if row==2 and i in [-2,2]: continue
    var scale_y=layout.randf_range(.82,1.21)
    var p=Vector3(side*(112.5+7.2*row),-.58+row*1.84,i*5.87+layout.randf_range(-.43,.43))
    var key="cottage2" if layout.randf()<.6 else "guildhall2"
    add_scenery(groups,key,p,Vector3(1.,scale_y,1.),yaw+layout.randf_range(-.08,.08))
  for i in [-1,1]:
   add_scenery(groups,"belfry2",Vector3(126.9*side,3.,i*11.75),Vector3(1.,.76 if i==side else 1.07,1.),yaw)

# Group nearby scenery only, so the camera can still cull distant chunks.
func add_scenery(groups,key,p,size,angle):
 var cell=Vector2i((Vector2(p.x,p.z)/24.).floor())
 if not groups.has(key): groups[key]={}
 if not groups[key].has(cell): groups[key][cell]=[]
 groups[key][cell].append(Transform3D(Basis(Vector3.UP,angle)*Basis.from_scale(size),p))

# A continuous highland ring. Sample in Cartesian coordinates to close the seam.
func highlands(world):
 var noise=FastNoiseLite.new()
 noise.seed=338
 noise.frequency=.025
 noise.fractal_octaves=5
 noise.fractal_type=FastNoiseLite.FRACTAL_RIDGED
 var surf=SurfaceTool.new()
 surf.begin(Mesh.PRIMITIVE_TRIANGLES)
 surf.set_material(material("ridge"))
 var divisions=640
 for row in 53:
  var t=row/52.
  for j in divisions:
   var a=TAU*j/divisions
   var p=Vector3(cos(a)*(135+72*t),0,sin(a)*(84+75*t))
   var ridge=noise.get_noise_2d(p.x,p.z)
   var rise=smoothstep(.0,.73,t)*(1.-smoothstep(.78,1.,t))
   p.y=-5.+rise*(15.+ridge*12.+6.1*sin(9.*a)+3.1*cos(17.*a))
   surf.add_vertex(p)
   if row==0: continue
   var left=(row-1)*divisions+j
   var right=(row-1)*divisions+(j+1)%divisions
   for index in [left,left+divisions,right,right,left+divisions,right+divisions]:
    surf.add_index(index)
 surf.generate_normals()
 var node=world.mesh_node(surf.commit(),Vector3.ZERO)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# Chamfered stepping stones and small shoreline rocks share a single surface.
func stone(surf,p,width,depth,height,angle):
 var rim=[]
 var top=[]
 var tint=rangef(.07,.97)
 surf.set_color(Color(tint,tint,tint))
 for i in 12:
  var a=TAU*i/12.+rangef(-.095,.095)
  var d=Vector3(signf(cos(a))*pow(absf(cos(a)),.54)*width,0,signf(sin(a))*pow(absf(sin(a)),.54)*depth)
  d=d.rotated(Vector3.UP,angle)*rangef(.87,1.04)
  rim.append(p+d-Vector3.UP*.025)
  top.append(p+d*rangef(.72,.91)+Vector3.UP*height*rangef(.71,.96))
 for i in 12:
  var j=(i+1)%12
  for vertex in [p+Vector3.UP*height,top[i],top[j],top[i],rim[i],rim[j],top[i],rim[j],top[j]]:
   surf.add_vertex(vertex)

func crossings(world):
 world.mesh_node(world.kit.bridge2,Vector3.ZERO)
 var glow=QuadMesh.new()
 glow.size=Vector2(2.35,2.35)
 glow.material=ShaderMaterial.new()
 glow.material.shader=preload("res://lantern.gdshader")
 for x in [-4.34,4.34]:
  for z in [-2.67,2.67]:
   var light=world.mesh_node(glow,Vector3(x,1.89,z))
   light.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var surf=SurfaceTool.new()
 surf.begin(Mesh.PRIMITIVE_TRIANGLES)
 surf.set_material(material("riverstone"))
 surf.set_smooth_group(-1)
 for side in [-1,1]:
  for j in range(-4,5):
   for row in [-1,0,1]:
    var p=Vector3(j*.85,0,side*15.+row*1.64+sin(j*3.)*.16)
    stone(surf,p,.429,.84,rangef(.068,.105),.085*sin(j+row))
  for j in 330:
   var z=rangef(-60.,60.)
   if z< -32. or Vale.crossing(z): continue
   var center=Vector3(Vale.river_x(z)+side*rangef(2.14,2.9),0,z)
   var radius=rangef(.055,.235)
   stone(surf,center,radius,radius*1.24,radius*.73,j)
 surf.generate_normals()
 world.mesh_node(surf.commit(),Vector3.ZERO)

func make_noise(noise):
 var im=noise.get_seamless_image(512,512,false,false,.15)
 im.generate_mipmaps()
 return im

func decorate(world):
 var surf=SurfaceTool.new()
 surf.begin(Mesh.PRIMITIVE_TRIANGLES)
 surf.set_material(material("field"))
 for j in 20600:
  var p=Vector3(rangef(-105.,105.),.007,rangef(-60.,60.))
  var town=Vector2(abs(p.x)-86,p.z*.87).length()
  if Vector2(p.x,p.z+46.).length()<12.: continue
  if absf(p.x-Vale.river_x(p.z))<2.78: continue
  var road=(abs(p.z)<2.8 and abs(p.x)<88.) or (absf(p.x)<69. and absf(absf(p.z)-Vale.trail_z(p.x))<1.7)
  if town<9.6 or road:
   if rng.randf()>.14 or town<4: continue
   var leaf=Color("9f592e") if j%2 else Color("b1843c")
   var tangent=Vector3.RIGHT.rotated(Vector3.UP,j*2.4)*.053
   var wing=Vector3(-tangent.z,.009,tangent.x)*.56
   sprig(surf,p,wing,tangent,leaf,leaf.lightened(.15))
   sprig(surf,p,wing,-tangent,leaf,leaf.darkened(.23))
   continue
  var bloom=j%21==0
  var green=Color("93ab40") if j%3 else Color("65863f")
  for k in (9 if bloom else 5):
   var a=rangef(0,TAU)
   var d=Vector3(cos(a),0,sin(a))
   var root=p+d*rangef(.01,.32)
   var h=rangef(.065,.315)
   var tip=Vector3.UP*h+d*.089
   sprig(surf,root,Vector3(-d.z,0,d.x)*.028,tip,Color("365b32"),green)
   if bloom:
    var c=[Color("fff4ce"),Color("ffad2d"),Color("d1afff")][j%3]
    sprig(surf,root+tip,d*.033,Vector3.UP*.051,c,c)
    sprig(surf,root+tip,Vector3(-d.z,0,d.x)*.032,Vector3.UP*.048,c,c)
 river_plants(surf)
 var field=world.mesh_node(surf.commit(),Vector3.ZERO)
 field.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func sprig(surf,p,w,tip,c,d):
 surf.set_color(c)
 surf.add_vertex(p-w)
 surf.add_vertex(p+w)
 surf.set_color(d)
 surf.add_vertex(p+tip)

# Bake banks and small pad clusters into the existing grass draw call.
func river_plants(surf):
 for side in [-1,1]:
  for j in 95:
   var z=rangef(-59.,59.)
   if z< -32. or absf(z)<3.65 or absf(absf(z)-15.)<3.8: continue
   var bank=Vector3(Vale.river_x(z)+side*rangef(2.36,2.95),.014,z)
   for blade in 17:
    var a=rangef(0.,TAU)
    var d=Vector3(cos(a),0,sin(a))
    var root=bank+d*rangef(.04,.31)
    var w=Vector3(-d.z,0,d.x)
    var tip=d*.17+Vector3.UP*rangef(.31,.77)
    sprig(surf,root,w*.068,tip,Color("204c44"),Color("a1b949"))
    if blade%7==0:
     var stem=Vector3.UP*rangef(.58,.8)+d*.08
     sprig(surf,root,w*.028,stem,Color("45603a"),Color("728d38"))
     sprig(surf,root+stem*.78,w*.046,stem*.42,Color("602e2b"),Color("e39844"))
   if j%3: continue
   for pad in 4:
    var p=bank+Vector3(-side*rangef(.65,1.4),.007*pad,rangef(-.51,.51))
    var radius=rangef(.11,.24)
    var color=Color("489868") if pad%2 else Color("76ae62")
    for i in 8:
     var a=i*TAU/9.
     surf.set_color(color)
     surf.add_vertex(p)
     for angle in [a,a+TAU/9.]:
      surf.add_vertex(p+Vector3(cos(angle),0,sin(angle))*radius)
     if pad==0:
      sprig(surf,p,Vector3(-sin(a),0,cos(a))*.079,Vector3(.11*cos(a),.15,.11*sin(a)),Color("f295ad"),Color("fffaef"))

func falling_leaves(world):
 var leaf=SurfaceTool.new()
 leaf.begin(Mesh.PRIMITIVE_TRIANGLES)
 var shader=ShaderMaterial.new()
 shader.shader=preload("res://drift.gdshader")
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
 surface.set_material(material("field"))
 for i in 76:
  var stem=Vector3(rangef(-.65,.65),0,rangef(-.65,.65))
  var dir=Vector3.FORWARD.rotated(Vector3.UP,rangef(0,TAU))
  var h=rangef(.095,.37)
  var tip=Vector3.UP*h+dir*h*rangef(.21,.81)
  var w=Vector3(-dir.z,0,dir.x)*rangef(.009,.024)
  var color=Color("718035").lerp(Color("b3a867"),rangef(.01,.76))
  sprig(surface,stem,w,tip,Color("344022"),color)
 var tuft=surface.commit()
 var groups={}
 var density=FastNoiseLite.new()
 density.frequency=.21
 density.seed=773
 for i in 19200:
  var p=Vector3(rangef(-105.,105.),.003,rangef(-60.,60.))
  var path=absf(p.z)-Vale.trail_z(p.x)
  if Vector2(p.x,p.z+46.).length()<12.: continue
  if absf(p.x-Vale.river_x(p.z))<2.75: continue
  if absf(p.z)<2.94 and absf(p.x)<88.: continue
  if absf(p.x)<69. and absf(path)<1.88: continue
  if Vector2(absf(p.x)-86,p.z*.87).length()<9.96: continue
  var thick=smoothstep(-.41,.76,density.get_noise_2d(p.x,p.z))
  var cell=Vector2i(floori(p.x/13.),floori(p.z/13.))
  if not groups.has(cell): groups[cell]=[]
  var size=Vector3(1.,.41+thick*1.03,1.)*rangef(.61,1.14)
  groups[cell].append(Transform3D(Basis(Vector3.UP,rangef(0,TAU))*Basis.from_scale(size),p))
 for instances in groups.values():
  var batch=MultiMesh.new()
  batch.transform_format=MultiMesh.TRANSFORM_3D
  batch.mesh=tuft
  batch.instance_count=instances.size()
  for i in instances.size(): batch.set_instance_transform(i,instances[i])
  var node=MultiMeshInstance3D.new()
  node.multimesh=batch
  node.visibility_range_end=48.
  node.visibility_range_end_margin=3.
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  world.grasses.add_child(node)


# Layer low ridges beyond the playable boundary. Keep the river mouths open.
func foothills(world):
 var s=SurfaceTool.new()
 s.begin(Mesh.PRIMITIVE_TRIANGLES)
 var paint=StandardMaterial3D.new()
 paint.cull_mode=BaseMaterial3D.CULL_DISABLED
 paint.vertex_color_use_as_albedo=true
 paint.roughness=1.
 s.set_material(paint)
 var divisions=300
 var pines=[]
 for row in 14:
  for j in divisions:
   var a=TAU*j/divisions
   var ray=Vector2(cos(a),sin(a))
   var edge=1./maxf(absf(ray.x)/106.,absf(ray.y)/61.)
   var t=row/13.
   var footprint=ray*(edge+t*53.)
   var rise=smoothstep(0.,.62,t)*(1.-smoothstep(.66,1.,t))
   var y=-.66+rise*(6.+2.4*sin(8.*a+t*6)+1.65*cos(a*13)+rangef(-1.22,1.22))
   y*=smoothstep(1.5,16.,absf(footprint.x))
   var p=Vector3(footprint.x,y-.16,footprint.y)
   s.set_color(Color("384237").lerp(Color("788078"),t))
   s.add_vertex(p)
   if row==0: continue
   if row<10 and absf(p.x)>5. and rng.randf()<.74:
    pines.append(p+Vector3(rangef(-.63,.63),-.49,rangef(-.63,.63)))
   var l=(row-1)*divisions+j
   var r=(row-1)*divisions+(j+1)%divisions
   for index in [l,r,l+divisions,r,r+divisions,l+divisions]: s.add_index(index)
 s.generate_normals()
 var ground=world.mesh_node(s.commit(),Vector3.ZERO)
 ground.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var fir=SurfaceTool.new()
 fir.begin(Mesh.PRIMITIVE_TRIANGLES)
 var treeline=ShaderMaterial.new()
 treeline.shader=preload("res://treeline.gdshader")
 treeline.set_shader_parameter("pine",preload("res://leaf_spray.gd").fir())
 fir.set_material(treeline)
 for axis in [Vector3.RIGHT,Vector3.FORWARD]:
  for pt in [Vector2.ZERO,Vector2.DOWN,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.RIGHT]:
   fir.set_uv(pt)
   fir.add_vertex(axis*(pt.x-.5)*5.7+Vector3.UP*pt.y*5.25)
 var batch=MultiMesh.new()
 batch.transform_format=MultiMesh.TRANSFORM_3D
 batch.mesh=fir.commit()
 batch.instance_count=pines.size()
 for i in pines.size():
  var scale=Vector3(1.,rangef(.59,1.24),1.)*rangef(.58,1.27)
  batch.set_instance_transform(i,Transform3D(Basis(Vector3.UP,rangef(0,TAU))*Basis.from_scale(scale),pines[i]))
 var node=MultiMeshInstance3D.new()
 node.multimesh=batch
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 world.add_child(node)

# Fan-shaped fronds with opposing leaflets. Reuse a single mesh in cells,
# and keep the brush below the smallest units' shoulders.
func undergrowth(world):
 var s=SurfaceTool.new()
 s.begin(Mesh.PRIMITIVE_TRIANGLES)
 s.set_material(material("field"))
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
 for i in 640:
  var p=Vector3(rangef(-102.,102.),.012,rangef(-59.,59.))
  if i<90:
   p.z=rangef(-59.,59.)
   p.x=Vale.river_x(p.z)+(1. if i%2 else -1.)*rangef(3.17,4.6)
  if Vector2(p.x,p.z+46.).length()<12.: continue
  if absf(p.z)<3.86 or absf(p.x-Vale.river_x(p.z))<3.12: continue
  if absf(absf(p.z)-Vale.trail_z(p.x))<2.58: continue
  if Vector2(absf(p.x)-86.,p.z*.87).length()<10.7: continue
  for j in range(4):
   var q=p+Vector3(rangef(-.65,.65),0,rangef(-.65,.65))
   add_scenery(groups,"fern",q,Vector3.ONE*rangef(.49,1.28),rangef(0,TAU))
 for items in groups.fern.values():
  var batch=MultiMesh.new()
  batch.transform_format=MultiMesh.TRANSFORM_3D
  batch.mesh=fern
  batch.instance_count=items.size()
  for i in items.size(): batch.set_instance_transform(i,items[i])
  var node=MultiMeshInstance3D.new()
  node.multimesh=batch
  node.visibility_range_end=36.
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  world.grasses.add_child(node)

func waysides(world):
 var s=SurfaceTool.new()
 s.begin(Mesh.PRIMITIVE_TRIANGLES)
 s.set_material(material("riverstone"))
 s.set_smooth_group(-1)
 for i in 400:
  var x=rangef(-66.,66.)
  var side=1. if i%2 else -1.
  var z=side*(rangef(2.19,3.13) if i%5<2 else Vale.trail_z(x)+rangef(-1.89,1.89))
  if absf(x-Vale.river_x(z))<3.73 or (absf(z)<3.2 and absf(x)<5.14): continue
  for j in range(5):
   var center=Vector3(x+rangef(-.45,.45),0,z+rangef(-.34,.34))
   var r=rangef(.021,.102)
   stone(s,center,r,r*rangef(.43,1.04),r*rangef(.27,.66),i+j)
 s.generate_normals()
 var gravel=world.mesh_node(s.commit(),Vector3.ZERO,world.grasses)
 gravel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
