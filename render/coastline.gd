extends RefCounted

# All shelves sit between the playable polygon and the navigable deep water.
# Do not change terrain ownership, visibility or the ship routing mask.
const Isles=preload("res://sim/archipelago.gd")
const Trails=preload("res://sim/causeways.gd")
const CELL=48.
var rng=RandomNumberGenerator.new()
var rocks={}
var pine={}
var shale={}
var shelf_noise=FastNoiseLite.new()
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
  # Deep, steep headlands alternate with gently sloping gravel banks.
  var ledge=smoothstep(-.5,.52,shelf_noise.get_noise_2dv(p)+band*.38)
  var width=clampf(2.38-ledge*1.31+band*.52+rng.randf_range(-.23,.23),.77,2.57)
  var lip=.031+ledge*.068+band*.026
  var along=Vector3(normal.x,0,normal.y)
  var v=Vector3(p.x,0,p.y)
  var inset=rng.randf_range(.19,.62)+.47*absf(band)
  var row=[v-along*inset-Vector3.UP*.054,v+along*rng.randf_range(-.12,.15)+Vector3.UP*lip,
   v+along*width*.56-Vector3.UP*rng.randf_range(.25,.45),v+along*width-Vector3.UP*.84,v+along*2.86-Vector3.UP*1.31]
  rows.append(row)
  # Break up the straight polygon edges with outcrops inside the
  # existing navigation setback. Keep bridge mouths and lanes clear.
  if ledge>.57 and not Isles.bridge(p+normal*2.):
   var prior=rng.state
   var span=.49+.56*ledge
   var keel=v+along*(1.33+.41*band)-Vector3.UP*.99
   var axis=Basis(Vector3.UP,atan2(-normal.y,normal.x)+rng.randf_range(-.24,.24))
   for j in 3:
    var slab=keel+Vector3.UP*(j*.209)-along*j*.193
    var size=Vector3(span*.91,.38+.19*ledge,span*rng.randf_range(.76,1.42))*(1.-j*.11)
    var cell=Vector2i(floori(slab.x/CELL),floori(slab.z/CELL))
    if not shale.has(cell): shale[cell]=[]
    shale[cell].append(Transform3D(axis*Basis.from_scale(size),slab))
   rng.state=prior
  if band>.18 and i%2==0 and not Isles.bridge(p+normal*2.):
   var point=v+along*(1.64+.61*band)-Vector3.UP*.94
   var radius=.43+.61*band
   var rise=.44+band*(1.07+.48*cos(i*.37))
   var saved=rng.state
   batch(rocks,point,Vector3(radius,rise,radius*.74))
   rng.state=saved
  if band>-.14 or rng.randf()<.18:
   var size=rng.randf_range(.24,.84)
   var height=rng.randf_range(.36,.94)
   batch(rocks,v+along*width*.83-Vector3.UP*.87,Vector3(size,height*(.47+.52*ledge),size*.74))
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
    surface.set_color(Color(.55,0.,0.))
    for pt in tri: surface.add_vertex(pt)

func build(world,land):
 rng.seed=421
 foam_noise.frequency=.063
 foam_noise.seed=708
 shelf_noise.frequency=.034
 shelf_noise.seed=907

 var shader=land.material("riverstone")
 shader.set_shader_parameter("tidal",true)
 land.Surfaces.bind(shader,"shingle","res://art/surfaces/shingle.png")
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
 var slab=SurfaceTool.new()
 slab.begin(Mesh.PRIMITIVE_TRIANGLES)
 slab.set_smooth_group(-1)
 slab.set_material(shader)
 land.stone(slab,Vector3.ZERO,1.,.94,1.,.31,true)
 slab.generate_normals()
 land.rng.state=old
 land.place_clusters(world.extras,shale,slab.commit(),108.)
 land.place_clusters(world.extras,rocks,rock.commit(),108.)
 land.place_clusters(world.extras,pine,world.kit.spruce0,131.)
