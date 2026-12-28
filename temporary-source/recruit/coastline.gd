extends RefCounted

# All shelves sit between the playable polygon and the navigable deep water.
# Do not change terrain ownership, visibility or the ship routing mask.
const Isles=preload("res://archipelago.gd")
const Trails=preload("res://causeways.gd")
const CELL=48.
var rng=RandomNumberGenerator.new()
var rocks={}
var pine={}
var foam_noise=FastNoiseLite.new()

func batch(groups,point,scale):
 var cell=Vector2i(floori(point.x/CELL),floori(point.z/CELL))
 if not groups.has(cell): groups[cell]=[]
 var basis=Basis(Vector3.UP,rng.randf_range(-PI,PI))*Basis.from_scale(scale)
 groups[cell].append(Transform3D(basis,point))

func shoreline(poly,surface):
 var winding=-1. if Geometry2D.is_polygon_clockwise(poly) else 1.
 var samples=[]
 for i in poly.size():
  var start=poly[i-1]
  var end=poly[i]
  var steps=ceili(start.distance_to(end)/.85)
  for j in steps:
   samples.append(start.lerp(end,float(j)/steps))
 var rows=[]
 for i in samples.size():
  var p=samples[i]
  var normal=samples[i-1].direction_to(samples[(i+1)%samples.size()]).orthogonal()*winding
  var band=foam_noise.get_noise_2dv(p)
  var width=1.61+band*.79+rng.randf_range(-.34,.34)
  var lip=.066+band*.055
  var along=Vector3(normal.x,0,normal.y)
  var v=Vector3(p.x,0,p.y)
  var inset=rng.randf_range(.19,.62)+.47*absf(band)
  var row=[v-along*inset-Vector3.UP*.054,v+along*rng.randf_range(-.12,.15)+Vector3.UP*lip,
   v+along*width*.56-Vector3.UP*rng.randf_range(.18,.57),v+along*width-Vector3.UP*.84,v+along*2.86-Vector3.UP*1.31]
  rows.append(row)
  # Break up the straight polygon edges with outcrops inside the
  # existing navigation setback. Keep bridge mouths and lanes clear.
  if band>.18 and i%2==0 and not Isles.bridge(p+normal*2.):
   var point=v+along*(1.64+.61*band)-Vector3.UP*.94
   var radius=.43+.61*band
   var rise=.44+band*(1.07+.48*cos(i*.37))
   var saved=rng.state
   batch(rocks,point,Vector3(radius,rise,radius*.74))
   rng.state=saved
  if band>-.14 or rng.randf()<.18:
   var size=rng.randf_range(.24,.84)
   batch(rocks,v+along*width*.67-Vector3.UP*.84,Vector3(size,rng.randf_range(.36,.94),size*.74))
  if band>.05:
   for j in 3:
    var size=rng.randf_range(.12,.48)
    batch(rocks,v-along*rng.randf_range(.08,.91)-Vector3.UP*.075,Vector3(size,size*.54,size*.79))
  if band>.31 and i%3==0:
   var root=p-normal*rng.randf_range(2.,5.)
   if Isles.region(root)>=0 and not Isles.bridge(root) and not Trails.on_trail(root) and absf(root.y+56.)>12.:
    batch(pine,Vector3(root.x,-.16,root.y),Vector3.ONE*rng.randf_range(.28,.87))
 for i in rows.size():
  var a=rows[i-1]
  var b=rows[i]
  for j in 4:
   for tri in [[a[j],b[j],a[j+1]],[b[j],b[j+1],a[j+1]]]:
    var normal=(tri[1]-tri[0]).cross(tri[2]-tri[0]).normalized()
    if normal.y>0.: tri.reverse()
    else: normal=-normal
    surface.set_normal(normal)
    surface.set_color(Color(.55,.55,.55))
    for pt in tri: surface.add_vertex(pt)

func build(world,land):
 rng.seed=421
 foam_noise.frequency=.063
 foam_noise.seed=708
 var shader=land.material("riverstone")
 shader.set_shader_parameter("tidal",true)
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 surface.set_material(shader)
 for polygon in Isles.polygons: shoreline(polygon,surface)
 var node=world.mesh_node(surface.commit(),Vector3.ZERO,world.extras)
 node.name="TidalShelf"
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var old=land.rng.state
 land.rng.seed=381
 var rock=SurfaceTool.new()
 rock.begin(Mesh.PRIMITIVE_TRIANGLES)
 rock.set_smooth_group(-1)
 rock.set_material(shader)
 land.stone(rock,Vector3.ZERO,1.,.94,1.,.15)
 rock.generate_normals()
 land.rng.state=old
 land.place_clusters(world.extras,rocks,rock.commit(),108.)
 land.place_clusters(world.extras,pine,world.kit.spruce0,131.)
