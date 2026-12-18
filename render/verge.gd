extends RefCounted

# Low roadside rosettes and seed heads. Keep them independent of harvestable
# forest, navigation, and the RNG used by the rest of the map.
const Isles=preload("res://sim/archipelago.gd")
const Roads=preload("res://sim/causeways.gd")
var rng=RandomNumberGenerator.new()
var flowers=SurfaceTool.new()
var patches={}

func triangle(a,b,c,color):
 var normal=(b-a).cross(c-a).normalized()
 flowers.set_normal(normal)
 flowers.set_color(color)
 for p in [a,b,c]: flowers.add_vertex(p)

func rosette(root,r,flower):
 var green=Color("51672e").lerp(Color("98904c"),rng.randf()*.76)
 for i in 13:
  var angle=i*2.4
  var d=Vector3(cos(angle),0,sin(angle))
  var w=Vector3(-d.z,0,d.x)*r*.123
  var span=r*rng.randf_range(.65,1.15)
  var height=rng.randf_range(.39,1.04)
  var elbow=root+(d*.43+Vector3.UP*height)*span
  var tip=root+(d+Vector3.UP*(height-.37))*span
  var spine=elbow-Vector3.UP*.026
  for sign_side in [-1.,1.]:
   var edge=elbow+w*sign_side
   triangle(root,edge,spine,green.darkened(.21))
   triangle(spine,edge,tip,green)
 if not flower: return
 var tip=root+Vector3(rng.randf_range(-.08,.08),r*1.61,.027)
 var stem=Vector3(.011,0,.006)
 triangle(root-stem,root+stem,tip,green)
 var petals=Color("f2d98f") if rng.randf()<.6 else Color("d7c4dd")
 for j in 9:
  var ray=Vector3(cos(j*2.4),0,sin(j*2.4))
  var p=tip-Vector3.UP*(.019*j)+.028*ray
  var side=ray.cross(Vector3.UP)*.021
  triangle(p-side,p+side,p+Vector3.UP*.043+ray*.012,petals)
  triangle(p-side,p+side,p+ray*.036-Vector3.UP*.02,petals.darkened(.16))

func patch(point,angle,scale):
 if Isles.region(point)<0 or Isles.bridge(point) or Roads.on_trail(point): return
 var cell=Vector2i((point/34.).floor())
 if not patches.has(cell): patches[cell]=[]
 var axes=Basis(Vector3.UP,angle).scaled(Vector3.ONE*scale)
 patches[cell].append(Transform3D(axes,Vector3(point.x,0.,point.y)))

func build(world,land):
 rng.seed=873291
 flowers.begin(Mesh.PRIMITIVE_TRIANGLES)
 var paint=ShaderMaterial.new()
 paint.shader=preload("res://render/shaders/verge.gdshader")
 flowers.set_material(paint)
 for i in 9:
  var root=Vector3(cos(2.4*i),0,sin(2.4*i))*sqrt(i)*.221
  rosette(root,rng.randf_range(.155,.329),i%3!=0)
 flowers.index()
 for route in Roads.TRACKS:
  for j in range(2,route.size(),2):
   var a=Vector2(route[j-2],route[j-1])
   var b=Vector2(route[j],route[j+1])
   var axis=a.direction_to(b)
   var t=rng.randf_range(1.,4.)
   while t<a.distance_to(b):
    var side=axis.orthogonal()*(1 if rng.randf()<.5 else -1)
    var center=a+axis*t+side*rng.randf_range(2.85,4.21)
    for k in rng.randi_range(2,6):
     var q=center+axis*(k*.72)+side*rng.randf_range(-.54,.54)
     var city=(q+Isles.TOWN*signf(q.x)).abs()
     if city.x<23. and city.y<11.: continue
     patch(q,rng.randf_range(-PI,PI),rng.randf_range(.51,1.22))
    t+=rng.randf_range(5.,15.)
 # Keep the gate and rampart clear. Mirror the two city gardens.
 for j in 52:
  var q=Vector2(rng.randf_range(-12.,12.),(1 if j%2 else -1)*rng.randf_range(9.86,10.91))
  var size=rng.randf_range(.61,1.18)
  for side in [-1,1]: patch((Isles.TOWN+q)*side,j*2.4,size)
 land.place_clusters(world.extras,patches,flowers.commit(),79.)
