extends RefCounted

# A single opaque cloth surface per fortress. Crossbars share the draw.
static func build(world,side):
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for z in [-9.,9.]:
  for x in [77.,83.,89.,95.]:
   var face=signf(z)
   hang(surface,Vector3(side*x,4.74,z+face*1.19),Vector3.RIGHT,Vector3.BACK*face)
   hang(surface,Vector3(side*x,3.76,z-face*1.08),Vector3.RIGHT,-Vector3.BACK*face)
  for x in [74.,98.]:
   var outward=Vector3.RIGHT*side*signf(x-86.)
   hang(surface,Vector3(x*side,4.74,z*.66)+outward*1.19,Vector3.BACK,outward)
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://standard.gdshader")
 mat.set_shader_parameter("dye",Color("075a87") if side<0 else Color("972720"))
 surface.set_material(mat)
 var node=world.mesh_node(surface.commit(),Vector3.ZERO)
 node.extra_cull_margin=.4
 node.visibility_range_end=105.
 return node

static func hang(surface,origin,across,out):
 for row in 7:
  for col in 8:
   for corner in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(1,1),Vector2(0,1),Vector2(0,0)]:
    var u=(col+corner.x)/8.
    var v=(row+corner.y)/6.
    var width=1.73
    var drop=v*(3.4-.82*absf(u-.5))
    if row==6:
     width=2.14
     drop=-.11*corner.y
     v=-1.
    surface.set_uv(Vector2(u,v))
    surface.set_normal(out)
    surface.add_vertex(origin+across*(u-.5)*width-Vector3.UP*drop)
