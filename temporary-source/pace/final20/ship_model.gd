extends RefCounted

static func build(world,b):
 var node=MeshInstance3D.new()
 world.add_child(node)
 node.position=world.pos(b.p)
 var wood=Color("704333")
 var gold=Color("d9a055")
 var flag=Color("258dc5") if b.t==0 else Color("be4137")
 var hull=SurfaceTool.new()
 hull.begin(Mesh.PRIMITIVE_TRIANGLES)
 var paint=world.mat(Color.WHITE)
 paint.vertex_color_use_as_albedo=true
 paint.cull_mode=BaseMaterial3D.CULL_DISABLED
 hull.set_material(paint)
 hull.set_smooth_group(-1)
 var last=[]
 for i in 13:
  var z=i*.5-3.
  var w=1.15*(1.-pow(absf(z)/3.,2.6))+.05
  var y=.34*pow(z/3.,2.)
  var row=[Vector3(-w,y,z),Vector3(-w,.13+y,z),Vector3(w,.13+y,z),Vector3(w,y,z),Vector3(w*.52,-1.2,z),Vector3(-w*.52,-1.2,z)]
  if i:
   for j in 6:
    hull.set_color([gold,wood.lightened(.2),gold,wood,wood,wood][j])
    var k=(j+1)%6
    for p in [last[j],last[k],row[k],last[j],row[k],row[j]]: hull.add_vertex(p)
  last=row
 for j in 8:
  var a=j/8.
  var c=a+.125
  hull.set_color(flag if j in [0,6,7] else Color("f2e4c4"))
  for uv in [Vector2(-1,a),Vector2(1,a),Vector2(1,c),Vector2(-1,a),Vector2(1,c),Vector2(-1,c)]:
   hull.add_vertex(Vector3(uv.x*(1.48-uv.y*.6),.97+uv.y*3.,.13+sin(uv.y*PI)*.75))
 hull.generate_normals()
 node.mesh=hull.commit()
 part(world,node,Vector3.UP*2.4,Vector3(.14,4.8,.14),wood)
 part(world,node,Vector3.UP*4.,Vector3(2.1,.12,.12),gold)
 part(world,node,Vector3(.5,4.55,0),Vector3(1.,.44,.08),flag)
 for side in [-1,1]:
  for i in 3:
   var p=Vector3(side*1.05,.4,i-1.)
   if b.k=="warship": part(world,node,p,Vector3(.93,.34,.34),Color("303541"))
   else: part(world,node,p*.76,Vector3(.48,.53,.8),gold)
 return node

static func part(world,node,p,size,color):
 var mesh=BoxMesh.new()
 mesh.size=size
 mesh.material=world.mat(color)
 world.mesh_node(mesh,p,node)
