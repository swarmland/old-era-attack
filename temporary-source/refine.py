p='world.gd'
s=open(p).read().replace('var view_model = Node3D.new()','var view_model = preload("res://arc.gd").new()')
s=s[:s.index(' # Stylized')]+s[s.index(' view_model.rotation'):]
s=s.replace(' var t = 0 if menu', ''' var overhead=cam.projection==Camera3D.PROJECTION_ORTHOGONAL
 cam.environment.fog_enabled=not overhead
 cam.environment.fog_depth_end=143 if not menu else 106
 var t = 0 if menu''').replace('.3,-.32+','.328,-.381+').replace('-.74+a.wait*.65','-.78+minf(.115,a.wait*.65)')
s=s.replace('   var ring = TorusMesh.new()', '''   var plane=PlaneMesh.new()
   plane.size=Vector2.ONE*e[3]*2.
   obj=mesh_node(plane,pos(e[1],.14))
   obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   var pulse=ShaderMaterial.new()
   pulse.shader=preload("res://pulse.gdshader")
   pulse.set_shader_parameter("tint",e[2])
   obj.material_override=pulse
   sparks(obj,e[2],e[3])
   effects.append([obj,.61,e[3]])
   continue
   var ring = TorusMesh.new()''')
s=s[:s.index('   var ring =')]+s[s.index('  else:\n   var length'):]
s=s.replace('  elif e[2]>0: e[0].scale=Vector3.ONE*(1.-e[1]*2.7)','''  elif e[2]>0:
   var a=1.-e[1]/.61
   e[0].material_override.set_shader_parameter("age",a)
   for j in e[0].get_child_count():
    var shard=e[0].get_child(j)
    var dir=Vector2.from_angle(j*2.4)
    shard.position=pos(dir*e[2]*(.12+.85*a),4*a*(1.-a)*(1.+j%5*.34))
    shard.rotation.z=a*6+j
    shard.scale=Vector3.ONE*(1.-a)

func sparks(parent,c,r):
 var shape=PrismMesh.new()
 shape.size=Vector3(.13,.28,.105)
 shape.material=mat(c.lightened(.29))
 shape.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 for j in mini(int(r*5),28):
  var shard=mesh_node(shape,Vector3.ZERO,parent)
  shard.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF''')
s=s.replace('  if not n.visible: continue','''  if not menu and me%4==1 and b.id!=me and not sim.solid(b):
   n.transparency=clampf(1.6-sim.u[me].p.distance_to(b.p),0.,.93) if RenderingServer.get_current_rendering_method()!="gl_compatibility" else 0.
  if not n.visible: continue''')
s=s.replace('  if not menu and me%4==1 and b.id!=me and not sim.solid(b):\n   n.transparency=clampf(1.6-sim.u[me].p.distance_to(b.p),0.,.93) if RenderingServer.get_current_rendering_method()!="gl_compatibility" else 0.','''  if not menu and me%4==1 and b.t==t and b.p.distance_to(sim.u[me].p)<.95: n.visible=false''')
open(p,'w').write(s)
