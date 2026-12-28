s=open('.tmp/old/world.gd').read().replace('008ca8','087f99').replace('e03b37','bb2e36').replace('var kit = {}','var kit = {}\nvar shade = PlaneMesh.new()')
a=s.index('   var surf =')
b=s.index(' add_child(cam)',a)
s=s[:a]+'''   var parts = {}
   for tri in data[k][1]:
    var part = int(tri[4])
    if not parts.has(part):
     var surface = SurfaceTool.new()
     surface.begin(Mesh.PRIMITIVE_TRIANGLES)
     surface.set_material(paint)
     parts[part]=surface
    var surf = parts[part]
    var c = COLORS[t] if tri[0]=="team" else Color(tri[0])
    var normal = (points[tri[2]]-points[tri[1]]).cross(points[tri[3]]-points[tri[1]]).normalized()
    surf.set_color(c*(.9+.1*normal.y))
    surf.set_normal(normal)
    for i in [1,3,2]: surf.add_vertex(points[tri[i]])
   for part in parts:
    var name_key=k+str(t)+("" if part==0 else str(part))
    kit[name_key]=parts[part].commit()
   if k in ["tree","maple","peak","mountain","gold","water","wall"]:
    kit[k+"2"]=kit[k+"0"]
    break
''' +s[b:]
a=s.index(' var env =')
b=s.index(' veil=mesh_node',a)
s=s[:a]+''' preload("res://landscape.gd").new().setup(self)
 var gradient=GradientTexture2D.new()
 gradient.fill=GradientTexture2D.FILL_RADIAL
 gradient.fill_from=Vector2(.5,.5)
 gradient.fill_to=Vector2(1,.5)
 gradient.gradient=Gradient.new()
 gradient.gradient.colors=PackedColorArray([Color(.06,.045,.08,.78),Color(.05,.04,.07,.36),Color(.05,.04,.07,0.)])
 gradient.gradient.offsets=PackedFloat32Array([0,.43,1])
 shade.material=mat(Color.WHITE)
 shade.material.albedo_texture=gradient
 shade.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 shade.material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
''' +s[b:]
s=s.replace('   var node = mesh_node(kit[b.k+str(b.t)],pos(b.p))','''   var model_key = b.k+str(b.t)
   if b.k=="tree" and b.id%5<2: model_key="maple2"
   var node = mesh_node(kit[model_key],pos(b.p))
   if kit.has(model_key+"-1"):
    for side in [-1,1]:
     var pivot=Node3D.new()
     node.add_child(pivot)
     pivot.position.y=.58
     mesh_node(kit[model_key+str(side)],Vector3.DOWN*.58,pivot)
   var shadow=mesh_node(shade,Vector3.UP*.034,node)
   shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   shadow.scale*=maxf(.69,b.r*1.53)
   if b.k=="tree": node.scale*=.89+.035*(b.id%6)
   if b.job==-2: node.scale*=1.4''')
s=s.replace('  if n.position.distance_to(goal)>.1: goal.y=abs(sin(sim.clock*10+b.id))*.16','''  var walking=n.position.distance_to(goal)>.07
  if n.get_child_count()==3:
   var stride=sin(sim.clock*13+b.id)*.79 if walking else 0.
   for leg in 2:
    var pivot=n.get_child(leg)
    pivot.rotation.x=lerpf(pivot.rotation.x,stride*(1-2*leg),minf(1,dt*21))
   if walking: goal.y=abs(stride)*.045
   n.get_child(2).position.y=.032/n.scale.y-n.position.y/n.scale.y
  elif walking: goal.y=abs(sin(sim.clock*10+b.id))*.05''')
s=s.replace('  n.rotation.y=b.face if b.k not in sim.SITES else 0.', '''  if b.k in sim.SITES: n.rotation.y=b.id*2.4
  else: n.rotation.y=lerp_angle(n.rotation.y,b.face,1. if menu or b.k in sim.BASES else minf(dt*16,1.))''')
open('world.gd','w').write(s)
