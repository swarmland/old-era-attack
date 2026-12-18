extends RefCounted

# A single opaque cloth surface per fortress. Crossbars share the draw.
static func build(world,side,noise_map):
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for z in [-9.,9.]:
  for x in [77.,95.]:
   var face=signf(z)
   hang(surface,Vector3(side*x,4.74,z+face*1.19),Vector3.RIGHT,Vector3.BACK*face)
  hang(surface,Vector3(side*86.,3.76,z-signf(z)*1.08),Vector3.RIGHT,-Vector3.BACK*signf(z))
  for x in [74.,98.]:
   var outward=Vector3.RIGHT*side*signf(x-86.)
   hang(surface,Vector3(x*side,4.74,z*.66)+outward*1.19,Vector3.BACK,outward)
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://render/shaders/standard.gdshader")
 mat.set_shader_parameter("noise_map",noise_map)
 mat.set_shader_parameter("dye",Color("075a87") if side<0 else Color("972720"))
 surface.set_material(mat)
 var node=world.mesh_node(surface.commit(),-world.Isles.CITY_SHIFT*side)
 node.extra_cull_margin=.4
 node.visibility_range_end=105.
 return node

static func hang(surface,origin,across,out):
 const ROWS=12
 const COLUMNS=18
 var exposure=.5+.5*sin(origin.x*5.19+origin.z*3.2)
 var scale=.79+.18*exposure
 for row in ROWS+1:
  for col in COLUMNS:
   for corner in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(1,1),Vector2(0,1),Vector2(0,0)]:
    var u=(col+corner.x)/float(COLUMNS)
    var v=(row+corner.y)/float(ROWS)
    var width=1.73*scale
    var drop=v*2.91+pow(v,4)*(.51-.98*absf(u-.5))
    drop=drop*scale+.073*pow(v,4)*sin(22.*u+exposure*9.)
    if row==ROWS:
     width=2.14*scale
     drop=-.11*corner.y
     v=-1.
    surface.set_uv(Vector2(u,v))
    surface.set_normal(out)
    surface.add_vertex(origin+across*(u-.5)*width-Vector3.UP*drop)
