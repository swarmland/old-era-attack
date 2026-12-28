extends Node3D
const COLORS = [Color("008ca8"),Color("e03b37"),Color("9c4abb")]
var kit = {}
var models = {}
var view_model = Node3D.new()
var cam = Camera3D.new()
var fog = Image.create(108,62,false,Image.FORMAT_RGBA8)
var veil
var fog_time = 0.
var effects = []
var flash = StandardMaterial3D.new()

func mat(c):
 var m = StandardMaterial3D.new()
 m.albedo_color=c
 return m

func mesh_node(mesh,position_3d,parent=self):
 var node = MeshInstance3D.new()
 node.mesh=mesh
 parent.add_child(node)
 node.position=position_3d
 return node

func block(p,s,c):
 var b = BoxMesh.new()
 b.size=s
 b.material=mat(c)
 return mesh_node(b,p)

func pos(p,h=0.):
 return Vector3(p.x,h,p.y)

func _ready():
 var data = JSON.parse_string(FileAccess.get_file_as_string("res://kit.json"))
 var paint = mat(Color.WHITE)
 paint.vertex_color_use_as_albedo=true
 paint.cull_mode=BaseMaterial3D.CULL_DISABLED
 flash.albedo_color=Color("ffb789")
 flash.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 for k in data:
  var points = []
  for v in data[k][0]: points.append(Vector3(v[0],v[1],v[2]))
  for t in 3:
   var surf = SurfaceTool.new()
   surf.begin(Mesh.PRIMITIVE_TRIANGLES)
   surf.set_material(paint)
   for tri in data[k][1]:
    var c = COLORS[t] if tri[0]=="team" else Color(tri[0])
    surf.set_color(c)
    surf.set_normal((points[tri[2]]-points[tri[1]]).cross(points[tri[3]]-points[tri[1]]).normalized())
    for i in [1,3,2]: surf.add_vertex(points[tri[i]])
   kit[k+str(t)]=surf.commit()
 add_child(cam)
 cam.current=true
 cam.add_child(view_model)
 # Stylized first-person arc caster.
 for piece in [
  [Vector3(0,0,0),Vector3(.17,.18,.65),"263249"],
  [Vector3(0,.08,-.01),Vector3(.135,.09,.55),"48637a"],
  [Vector3(0,.01,-.4),Vector3(.12,.12,.26),"132237"],
  [Vector3(0,.01,-.51),Vector3(.14,.14,.05),"ffae41"],
  [Vector3(0,.014,.25),Vector3(.18,.19,.055),"f3b645"],
  [Vector3(0,.14,-.1),Vector3(.045,.035,.29),"58fff8"],
  [Vector3(0,-.13,.07),Vector3(.145,.22,.16),"784536"],
  [Vector3(-.12,-.15,-.19),Vector3(.15,.18,.23),"188797"]]:
  var obj = block(piece[0],piece[1],Color(piece[2]))
  obj.reparent(view_model,false)
  obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 view_model.rotation.y=.16
 var env = Environment.new()
 env.background_mode=Environment.BG_COLOR
 env.background_color=Color("a4d7dd")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("d6e6ff")
 env.ambient_light_energy=.46
 env.fog_enabled=true
 env.fog_light_color=Color("afdbde")
 env.fog_density=.003
 cam.environment=env
 var sun = DirectionalLight3D.new()
 add_child(sun)
 sun.rotation_degrees=Vector3(-47,-37,0)
 sun.light_color=Color("fff0cc")
 sun.light_energy=.72
 sun.shadow_enabled=true
 sun.directional_shadow_max_distance=92
 block(Vector3(0,-1.6,0),Vector3(106,3.2,60),Color("689849"))
 block(Vector3(0,-2.1,0),Vector3(450,1,450),Color("1b7188"))
 block(Vector3(0,.006,0),Vector3(82,.012,6),Color("ba905c"))
 for x in [-41,41]:
  block(Vector3(x,.016,0),Vector3(17,.02,21),Color("bf9a6f"))
  for z in [-12,12]:
   for j in 6:
    var tree = mesh_node(kit.tree2,Vector3(x-9+j*3,0,z*2))
    tree.scale*=1.65
 var rng = RandomNumberGenerator.new()
 rng.seed=89
 for i in 680:
  var x = rng.randf_range(-52,52)
  var z = rng.randf_range(-29,29)
  if abs(x)>32 and abs(z)<11: continue
  var road = abs(z)<3.3
  var c = ["c59c67","b08b55"] if road else ["79a550","618d47","9ab952"]
  var patch = block(Vector3(x,.017,z),Vector3(rng.randf_range(.24,1.5),.016,rng.randf_range(.14,.68)),Color(c[rng.randi()%c.size()]))
  patch.rotation.y=rng.randf_range(-.3,.3)
  patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 for i in 75:
  var x = rng.randf_range(-95,95)
  var z = rng.randf_range(39,63)*(-1 if i%2 else 1)
  var cliff = mesh_node(kit.mountain2,Vector3(x,-3,z))
  cliff.scale*=rng.randf_range(2,6)
 veil=mesh_node(PlaneMesh.new(),Vector3.UP*.07)
 veil.mesh.size=Vector2(108,62)
 var m = mat(Color.WHITE)
 m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.albedo_texture=ImageTexture.create_from_image(fog)
 veil.material_override=m
 veil.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func render(sim,me,dt):
 var menu = me<0
 var t = 0 if menu else sim.u[me].t
 view_model.visible=not menu and me%4==1 and not sim.u[me].scope
 if view_model.visible:
  var a = sim.u[me]
  view_model.position=Vector3(.3,-.32+sin(sim.clock*11)*a.move.length()*.012,-.74+a.wait*.65)
 veil.visible=not menu
 fog_time-=dt
 if not menu and fog_time<=0:
  fog_time=.18
  fog.fill(Color(.04,.08,.17,.72))
  for b in sim.u.values():
   if b.t!=t or b.hp<=0: continue
   var r = 38 if b.k=="shooter" else (25 if b.k=="scout" else 18)
   for j in range(-r,r+1):
    var w = int(sqrt(r*r-j*j))
    fog.fill_rect(Rect2i(int(b.p.x)+54-w,int(b.p.y)+31+j,w*2+1,1),Color.TRANSPARENT)
  veil.material_override.albedo_texture.update(fog)
 for id in models.keys():
  if not sim.u.has(id):
   models[id].queue_free()
   models.erase(id)
 for b in sim.u.values():
  if not models.has(b.id):
   var node = mesh_node(kit[b.k+str(b.t)],pos(b.p))
   if b.id<8: node.scale*=1.43
   models[b.id]=node
  var n = models[b.id]
  n.visible=b.hp>0 and (menu or b.t==t or b.k in sim.SITES or b.k=="palace" or sim.seen(b.p,t))
  if b.id==me and b.k=="shooter": n.visible=false
  if not menu and me%4==2 and sim.solid(b):
   var eye = Vector2(cam.position.x,cam.position.z)
   var nearest = Geometry2D.get_closest_point_to_segment(b.p,eye,sim.u[me].p)
   if nearest.distance_to(b.p)<b.r+1.25: n.visible=false
  if not n.visible: continue
  var goal = pos(b.p)
  if goal.distance_to(n.position)>5: n.position=goal
  if n.position.distance_to(goal)>.1: goal.y=abs(sin(sim.clock*10+b.id))*.16
  n.position=n.position.lerp(goal,minf(1,dt*20))
  n.rotation.y=b.face if b.k not in sim.SITES else 0.
  n.material_override=flash if b.hit>0 else null
 for e in sim.effects:
  if menu or not sim.seen(e[1],t): continue
  var obj
  if e[3]>0:
   var ring = TorusMesh.new()
   ring.inner_radius=e[3]-.13
   ring.outer_radius=e[3]+.13
   obj=mesh_node(ring,pos(e[1],.28))
  else:
   var length = e[0].distance_to(e[1])
   if length<.05: continue
   obj=block(pos((e[0]+e[1])*.5,1.24),Vector3(.065,.065,length),e[2])
   obj.look_at(pos(e[1],1.24))
  obj.material_override=mat(e[2])
  obj.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  effects.append([obj,.34 if e[3]>0 else .1,e[3]])
 sim.effects.clear()
 for e in effects.duplicate():
  e[1]-=dt
  if e[1]<=0:
   e[0].queue_free()
   effects.erase(e)
  elif e[2]>0: e[0].scale=Vector3.ONE*(1.-e[1]*2.7)

func point(pixel):
 var origin = cam.project_ray_origin(pixel)
 var ray = cam.project_ray_normal(pixel)
 var v = origin+ray*(origin.y/maxf(.001,-ray.y))
 return Vector2(v.x,v.z)
