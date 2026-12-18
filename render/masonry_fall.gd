extends RefCounted

# Deterministic visual debris. One chipped stone mesh, with the trajectory
# packed per instance in the stone's own frame. No simulation bodies or RNG.
const COUNT=448

static func block():
 var shape=SurfaceTool.new()
 shape.begin(Mesh.PRIMITIVE_TRIANGLES)
 shape.set_smooth_group(-1)
 var rings=[]
 for y in [-.27,-.19,.17,.27]:
  var row=[]
  for p in [Vector2(-.48,-.21),Vector2(-.39,-.34),Vector2(.41,-.34),Vector2(.5,-.24),
   Vector2(.5,.17),Vector2(.32,.34),Vector2(-.45,.33),Vector2(-.5,.25)]:
   var f=.83 if absf(y)>.22 else 1.
   row.append(Vector3(p.x*f,y+.032*sin(17.*p.x+8.*p.y),p.y*f))
  rings.append(row)
 for i in 8:
  var j=(i+1)%8
  for k in 3:
   var a=rings[k]
   var b=rings[k+1]
   for v in [a[i],a[j],b[j],a[i],b[j],b[i]]: shape.add_vertex(v)
  for v in [Vector3.UP*.27,rings[3][i],rings[3][j],Vector3.DOWN*.27,rings[0][j],rings[0][i]]:
   shape.add_vertex(v)
 shape.generate_normals()
 shape.index()
 return shape.commit()

static func build(parent,source,data):
 var stones=MultiMesh.new()
 stones.transform_format=MultiMesh.TRANSFORM_3D
 stones.use_custom_data=true
 stones.instance_count=COUNT
 stones.mesh=block()
 var material=ShaderMaterial.new()
 material.shader=preload("res://render/shaders/masonry_fall.gdshader")
 for key in ["noise_map","blocks_diff"]:
  material.set_shader_parameter(key,source.get_shader_parameter(key))
 stones.mesh.surface_set_material(0,material)
 stones.buffer=data
 stones.custom_aabb=AABB(Vector3(-9.,-1.,-4.),Vector3(18.,13.,13.))
 var rubble=MultiMeshInstance3D.new()
 rubble.multimesh=stones
 parent.add_child(rubble)
 return rubble

# Three rows of the affine transform followed by four custom floats.
static func trajectories():
 var data=PackedFloat32Array()
 var rng=RandomNumberGenerator.new()
 rng.seed=45786
 for i in COUNT:
  var angle=rng.randf_range(-1.56,1.56)
  var dir=Vector3(sin(angle),0.,cos(angle))
  var scale=rng.randf_range(.32,.74) if i<146 else rng.randf_range(.075,.34)
  var start=dir*rng.randf_range(1.15,2.43)
  start.y=rng.randf_range(4.7,8.7)
  var spread=rng.randf_range(2.3,5.7) if i<315 else rng.randf_range(4.6,7.2)
  var finish=dir*spread
  # Deep rubble inside the breach, smaller isolated chips at its foot.
  finish.y=scale*.32+maxf(0.,5.74-spread)*rng.randf_range(.68,1.22)
  var basis=Basis(Vector3.UP,rng.randf_range(-PI,PI)).scaled(Vector3.ONE*scale)
  var delta=basis.inverse()*(finish-start)
  var delay=.03+.08*(start.y-4.7)+rng.randf_range(.0,.39)
  data.append_array(PackedFloat32Array([
   basis.x.x,basis.y.x,basis.z.x,start.x,
   basis.x.y,basis.y.y,basis.z.y,start.y,
   basis.x.z,basis.y.z,basis.z.z,start.z,
   delta.x,delta.y,delta.z,delay]))
 return data

# Reuse landing sites for low, staggered dust puffs. The billboards
# are children of the keep and are culled together after the reveal.
static func dust(parent,source,data):
 var puffs=MultiMesh.new()
 puffs.transform_format=MultiMesh.TRANSFORM_3D
 puffs.use_custom_data=true
 puffs.instance_count=22
 puffs.mesh=QuadMesh.new()
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://render/shaders/masonry_dust.gdshader")
 mat.set_shader_parameter("noise_map",source.get_shader_parameter("noise_map"))
 puffs.mesh.material=mat
 for i in puffs.instance_count:
  var j=i*16
  var end=Vector3(data[j+3],data[j+7],data[j+11])
  var delta=Vector3(data[j+12],data[j+13],data[j+14])
  for axis in 3:
   var k=j+axis*4
   end[axis]+=Vector3(data[k],data[k+1],data[k+2]).dot(delta)
  var seed=fposmod(data[j+15]*173.53,1.)
  var lift=.42+2.1*seed
  var hit=data[j+15]+(lift+sqrt(lift*lift+19.62*(data[j+7]-end.y)))/9.81
  puffs.set_instance_transform(i,Transform3D(Basis.IDENTITY,end))
  puffs.set_instance_custom_data(i,Color(seed,hit,0.,0.))
 puffs.custom_aabb=AABB(Vector3(-9.,-2.,-4.),Vector3(18.,13.,14.))
 var cloud=MultiMeshInstance3D.new()
 cloud.multimesh=puffs
 cloud.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(cloud)
 return cloud
