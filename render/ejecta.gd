extends RefCounted

# One reusable patch of fragmented soil. World placement, rotation,
# launch and settling are per impact, without individual physics bodies.
const CHUNKS=54
const BANKS=80
const FLOOR_SECTORS=32
const CLUMP_VERTICES=48

static func build(noise,landings):
 var rng=RandomNumberGenerator.new()
 rng.seed=68391
 var mesh=SurfaceTool.new()
 mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
 mesh.set_smooth_group(-1)
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://render/shaders/ejecta.gdshader")
 mat.set_shader_parameter("noise_map",noise)
 mat.set_shader_parameter("city_offset",preload("res://sim/archipelago.gd").OFFSET)
 const Maps=preload("res://render/surface_maps.gd")
 Maps.bind(mat,"soil_diff","res://art/surfaces/"+Maps.MAPS.soil+"_diff_1k.jpg")
 Maps.bind(mat,"ground_normals",Maps.GROUND_NORMALS)
 Maps.bind(mat,"turf_diff","res://art/surfaces/"+Maps.MAPS.turf+"_diff_1k.jpg")
 Maps.bind(mat,"cliff_diff","res://art/surfaces/"+Maps.MAPS.cliff+"_diff_1k.jpg")
 mesh.set_material(mat)
 for i in CHUNKS:
  # Fines collect in short fans. Distort the angular spacing while
  # keeping the generator deterministic and the total mesh size fixed.
  var yaw=i*2.39996
  yaw+=.22*sin(yaw*4.0)+.095*sin(i*1.72)
  var radial=Vector3(cos(yaw),0.,sin(yaw))
  var tangent=radial.cross(Vector3.UP)
  var radius=rng.randf_range(.41,.76) if i<31 else rng.randf_range(.74,1.17)
  # Some of the inner clumps tumble back into the cut. Reuse the
  # original random sample to preserve the distribution outside it.
  if i<31 and i%3==0: radius=.085+.68*(radius-.41)
  if i>=31: radius=.61+(radius-.74)*1.86+.093*sin(3.*yaw)
  var center=radius*radial
  var width=rng.randf_range(.032,.093)*(1. if i<31 else .87)
  var height=width*rng.randf_range(.49,1.04)
  var shoulder=[]
  var ring=[]
  for j in 5:
   var a=TAU*j/5.
   var dir=radial*cos(a)+tangent*sin(a)*1.47
   var offset=dir*width*rng.randf_range(.79,1.23)
   ring.append(center+offset-Vector3.UP*.017)
   var top=offset*(.66+.19*cos(a*2.+yaw))+.13*width*tangent
   shoulder.append(center+top+Vector3.UP*height*(.81+.25*sin(a+yaw)))
  mesh.set_uv(Vector2(center.x,center.z))
  var timing=Vector2(rng.randf(),rng.randf())
  mesh.set_uv2(timing)
  if radius>=.39: landings.append([Vector3(center.x,width,center.z),timing])
  for j in 5:
   var k=(j+1)%5
   for v in [ring[j],ring[k],shoulder[k],ring[j],shoulder[k],shoulder[j]]:
    mesh.add_vertex(v)
  for j in range(1,4):
   for v in [shoulder[0],shoulder[j],shoulder[j+1],ring[0],ring[j+1],ring[j]]:
    mesh.add_vertex(v)
 # Stitch the inner and outer slopes into one continuous bank. Vary
 # the crest and the fracture width independently along its perimeter.
 var rows=[]
 for i in BANKS:
  var a=TAU*i/BANKS
  var axis=Vector3(cos(a),0.,sin(a))
  var lip=.548+.065*sin(3.*a)+.044*cos(7.*a)+rng.randf_range(-.042,.042)
  var height=.056+.027*sin(5.*a)+.019*cos(9.*a)+rng.randf_range(-.027,.029)
  var reach=rng.randf_range(.114,.257)
  rows.append([axis*(lip-.21)-Vector3.UP*.048,
   axis*(lip-.093)+Vector3.UP*(height*.54),axis*lip+Vector3.UP*height,
   axis*(lip+.069)+Vector3.UP*(height*.68),
   axis*(lip+reach)-Vector3.UP*.062])
 for i in BANKS:
  var a=rows[i]
  var b=rows[(i+1)%BANKS]
  for j in 4:
   mesh.set_uv2(Vector2(2.+j,.5+.24*sin(i*.31)))
   for v in [a[j],a[j+1],b[j+1],a[j],b[j+1],b[j]]:
    mesh.set_uv(Vector2(v.x,v.z))
    mesh.add_vertex(v)
 # The shallow bowl extends under the raised inner bank. Its two
 # radial bands share the same draw as the flying soil.
 for i in FLOOR_SECTORS:
  var a=Vector3.RIGHT.rotated(Vector3.UP,TAU*i/FLOOR_SECTORS)
  var b=Vector3.RIGHT.rotated(Vector3.UP,TAU*(i+1)/FLOOR_SECTORS)
  mesh.set_uv2(Vector2(6.,.5))
  for v in [Vector3.ZERO,b*.21,a*.21,a*.21,b*.21,b*.39,a*.21,b*.39,a*.39]:
   mesh.set_uv(Vector2(v.x,v.z))
   mesh.add_vertex(v)
 mesh.generate_normals()
 return mesh.commit()

