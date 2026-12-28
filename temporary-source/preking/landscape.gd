extends RefCounted
var rng=RandomNumberGenerator.new()
var noise_map
func rangef(a,b):
 return rng.randf_range(a,b)

func material(path):
 var m=ShaderMaterial.new()
 m.shader=load("res://"+path+".gdshader")
 if path!="field": m.set_shader_parameter("noise_map",noise_map)
 return m

func setup(world):
 rng.seed=117
 var noise=FastNoiseLite.new()
 noise.frequency=.051
 noise.fractal_octaves=5
 noise_map=ImageTexture.create_from_image(make_noise(noise))
 var env=Environment.new()
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 env.sky.sky_material=material("horizon")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("bacfea")
 env.ambient_light_energy=.52
 env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
 env.fog_enabled=true
 env.fog_light_color=Color("d7d7de")
 env.fog_density=.009
 env.fog_sky_affect=0.
 env.fog_mode=Environment.FOG_MODE_DEPTH
 env.fog_depth_begin=14
 env.fog_depth_end=117
 env.fog_depth_curve=1.54
 world.cam.environment=env
 var sun=DirectionalLight3D.new()
 world.add_child(sun)
 sun.rotation_degrees=Vector3(-36,-47,0)
 sun.light_color=Color("ffdda7")
 sun.light_energy=.83
 sun.shadow_enabled=true
 sun.shadow_bias=.045
 sun.directional_shadow_max_distance=90
 sun.directional_shadow_blend_splits=true
 var ground=world.block(Vector3(0,-1.6,0),Vector3(106,3.2,60),Color.WHITE)
 ground.material_override=material("meadow")
 world.block(Vector3(0,-1.25,0),Vector3(450,1,450),Color.WHITE).material_override=material("water")
 for i in 98:
  var a=i*2.4
  var far=i%3==0
  var p=Vector3(cos(a)*rangef(64,94),-4,sin(a)*rangef(44,71))
  if far: p*=1.33
  var peak=world.mesh_node(world.kit.peak2,p)
  var w=rangef(5,12)
  peak.scale=Vector3(w,rangef(5,12) if far else rangef(3,7),w)
  peak.rotation.y=a
  peak.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 for i in 155:
  var side=1 if i%2 else -1
  var p=Vector3(rangef(-53,53),-.6,rangef(29.8,34)*side)
  if i>103: p=Vector3(rangef(53.4,56)*side,-.6,rangef(-29,29))
  var tree=world.mesh_node(world.kit.maple2 if i%5<2 else world.kit.tree2,p)
  tree.scale*=rangef(.68,1.58)
  tree.rotation.y=rangef(-PI,PI)
 decorate(world)

func make_noise(noise):
 var im=noise.get_seamless_image(512,512,false,false,.15)
 im.generate_mipmaps()
 return im

func decorate(world):
 var surf=SurfaceTool.new()
 surf.begin(Mesh.PRIMITIVE_TRIANGLES)
 surf.set_material(material("field"))
 for j in 9400:
  var p=Vector3(rangef(-52.,52.),.007,rangef(-29.5,29.5))
  var town=Vector2(abs(p.x)-41,p.z*.87).length()
  var road=abs(p.z)<2.8 and abs(p.x)<41.
  if town<9.6 or road:
   if rng.randf()>.14 or town<4: continue
   var leaf=Color("dc7536") if j%2 else Color("d9aa46")
   sprig(surf,p,Vector3(.085,0,.04),Vector3(-.08,.01,.16),leaf,leaf)
   continue
  var bloom=j%14==0
  var green=Color("93ab40") if j%3 else Color("65863f")
  for k in (9 if bloom else 5):
   var a=rangef(0,TAU)
   var d=Vector3(cos(a),0,sin(a))
   var root=p+d*rangef(.01,.32)
   var h=rangef(.065,.265)
   var tip=Vector3.UP*h+d*.089
   sprig(surf,root,Vector3(-d.z,0,d.x)*.042,tip,Color("365b32"),green)
   if bloom:
    var c=[Color("fff4ce"),Color("ffad2d"),Color("d1afff")][j%3]
    sprig(surf,root+tip,d*.064,Vector3.UP*.097,c,c)
    sprig(surf,root+tip,Vector3(-d.z,0,d.x)*.06,Vector3.UP*.09,c,c)
 var field=world.mesh_node(surf.commit(),Vector3.ZERO)
 field.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func sprig(surf,p,w,tip,c,d):
 surf.set_color(c)
 surf.add_vertex(p-w)
 surf.add_vertex(p+w)
 surf.set_color(d)
 surf.add_vertex(p+tip)
