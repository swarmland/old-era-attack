p='landscape.gd'
s=open(p).read().replace(' env.fog_light_color=Color("c4d2de")',' env.fog_light_color=Color("a0b8cc")').replace(' env.fog_depth_begin=16',' env.fog_depth_begin=22').replace(' env.fog_depth_curve=1.17',' env.fog_depth_curve=1.36')
s=s.replace(' var scenery={}\n',' ground.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF\n var scenery={}\n')
s=s.replace(' world.block(Vector3(0,-1.25,0),Vector3(450,1,450),Color.WHITE).material_override=material("water")',' var sea=world.block(Vector3(0,-1.25,0),Vector3(450,1,450),Color.WHITE)\n sea.material_override=material("water")\n sea.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF')
s=s.replace('   if mesh_name=="curtain2": world.add_child(node)','''   # Distant backdrops sit beyond the playable boundary.
   if mesh_name in ["autumn2","grove2","belfry2","cottage2","guildhall2"]:
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   if mesh_name=="curtain2": world.add_child(node)''')
s=s.replace('func decorate(world):\n var surf=SurfaceTool.new()\n surf.begin(Mesh.PRIMITIVE_TRIANGLES)\n surf.set_material(material("field"))','''func blades(paint):
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 surface.set_material(paint)
 return surface

func decorate(world):
 var patches={}
 var paint=material("field")''')
s=s.replace('  var road=(abs(p.z)', '''  var cell=Vector2i(floori(p.x/24.),floori(p.z/24.))
  if not patches.has(cell): patches[cell]=blades(paint)
  var surf=patches[cell]
  var road=(abs(p.z)''')
s=s.replace(' river_plants(surf)\n var field=world.mesh_node(surf.commit(),Vector3.ZERO,world.extras)',''' # Keep one material and preserve placement order. Each patch gets an
 # independent bounding box for camera culling.
 for surf in patches.values():
  var node=world.mesh_node(surf.commit(),Vector3.ZERO,world.extras)
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  world.ground_cover.append(node)
 var bank=blades(material("field"))
 river_plants(bank)
 var field=world.mesh_node(bank.commit(),Vector3.ZERO,world.extras)''')
s=s.replace('# Bake banks and small pad clusters into the existing grass draw call.','# Reeds and lilies stay visible even at strategic zoom.')
s=s.replace('  node.visibility_range_end=48.\n  node.visibility_range_end_margin=3.', '  node.visibility_range_end=39.\n  node.visibility_range_end_margin=1.')
open(p,'w').write(s)
p='world.gd'
s=open(p).read().replace('var grasses=Node3D.new()','''var grasses=Node3D.new()
var ground_cover=[]
var overhead_cover=false''')
s=s.replace('func adapt(dt):','''func cover_budget():
 # Orthographic cameras sit high above the ground even when zoomed in.
 # Use the frustum there. Perspective blades fade before cell culling.
 for patch in ground_cover:
  patch.visible=not wide
  patch.visibility_range_end=0. if overhead_cover else 56.

func adapt(dt):''')
s=s.replace(' if wide!=far_zoom:\n  wide=far_zoom\n  apply_budget(detail)',' if wide!=far_zoom or overhead_cover!=overhead:\n  wide=far_zoom\n  overhead_cover=overhead\n  cover_budget()\n  apply_budget(detail)')
s=s.replace(' landscape.setup(self)',' landscape.setup(self)\n cover_budget()')
open(p,'w').write(s)
p='field.gdshader'
s=open(p).read().replace(' float bend=smoothstep(.01,.48,p.y);',''' float bend=smoothstep(.01,.48,p.y);
 // Sink distant blades into the turf before their cell is culled.
 float fade=(1.-PROJECTION_MATRIX[3][3])*smoothstep(23.,38.,distance(p,CAMERA_POSITION_WORLD));
 VERTEX.y*=1.-fade;''').replace(' tint=COLOR.rgb*(.93+.07*gust);',''' float back=clamp(dot(normalize(CAMERA_POSITION_WORLD-p),vec3(.67,-.49,-.56)),0.,1.);
 tint=COLOR.rgb*(.93+.07*gust)*mix(vec3(.83,.88,.83),vec3(1.17,1.08,.91),bend);
 tint+=vec3(.115,.074,.023)*back*back*bend;''')
open(p,'w').write(s)
