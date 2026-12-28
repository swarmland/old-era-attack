extends Node3D
const COLORS = [Color("087f99"),Color("bb2e36"),Color("9c4abb")]
var kit = {}
var preview_race=-1
const FIGHTERS=["warrior","sun_knight","stonewarden","reaver"]
const MAGES=["wizard","archon","geomancer","stormbinder"]
var spell_preview={}
var wall_ghosts=[]
var champion
var featured=""
const REALMS=["shooter","king","palace","soldier","archer","cavalry","villager","scout","tower","armory","academy","stable","siege"]
const PALETTES=[
 {},
 {"e5cc9f":"cfddad","c3afa0":"a6b88b","d2c2ac":"c6d7ab","dfcbb2":"dce4bd","ffb733":"94f4ac","bc743a":"418960","30344b":"253e38","46526a":"426a55","8ea5b6":"96c795"},
 {"e5cc9f":"887672","c3afa0":"645661","d2c2ac":"7b6b6c","dfcbb2":"94807a","ffb733":"ff903d","bc743a":"b6542c","fff0c6":"dda366","30344b":"382c39","46526a":"604451","8ea5b6":"ce834d"},
 {"ffb733":"c478fc","bc743a":"824589","46526a":"473253","8ea5b6":"a7ba86","1e2a40":"282036"}]

var shade = PlaneMesh.new()
var models = {}
var view_model = preload("res://arc.gd").new()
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

func guardian_crystals(node,tint):
 var orbit=Node3D.new()
 orbit.name="Orbit"
 node.add_child(orbit)
 var crystal=SphereMesh.new()
 crystal.radial_segments=5
 crystal.rings=1
 crystal.radius=.105
 crystal.height=.48
 crystal.material=mat(tint)
 crystal.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 for j in 5:
  var angle=TAU*j/5.
  var shard=mesh_node(crystal,Vector3(cos(angle),0,sin(angle)),orbit)
  shard.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  shard.rotation=Vector3(.38,-angle,0.)

func _ready():
 var data = JSON.parse_string(FileAccess.get_file_as_string("res://kit.json"))
 var paint = mat(Color.WHITE)
 paint.vertex_color_use_as_albedo=true
 paint.cull_mode=BaseMaterial3D.CULL_DISABLED
 flash.albedo_color=Color("ffb78966")
 flash.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 flash.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 var canopy=ShaderMaterial.new()
 canopy.shader=preload("res://canopy.gdshader")
 var enamel=ShaderMaterial.new()
 enamel.shader=preload("res://enamel.gdshader")
 for k in data:
  var points = []
  for v in data[k][0]: points.append(Vector3(v[0],v[1],v[2]))
  for variant in (2 if k in FIGHTERS or (k in MAGES and k!="archon") else (6 if k in REALMS else 3)):
   var t=variant%2 if k in REALMS else variant
   var race=int(variant/2) if k in REALMS else 0
   if k in FIGHTERS: race=FIGHTERS.find(k)
   if k in MAGES: race=MAGES.find(k)
   var parts = {}
   for tri in data[k][1]:
    var part = int(tri[4])
    if not parts.has(part):
     var surface = SurfaceTool.new()
     surface.begin(Mesh.PRIMITIVE_TRIANGLES)
     if k in ["maple","tree"]: surface.set_material(canopy)
     elif k in FIGHTERS or k in MAGES or k in ["king","shooter","guard","bridge","gold","mountain","golem"]: surface.set_material(enamel)
     else: surface.set_material(paint)
     parts[part]=surface
    var surf = parts[part]
    var c = COLORS[t] if tri[0]=="team" else Color(PALETTES[race].get(tri[0],tri[0]))
    var normal = (points[tri[2]]-points[tri[1]]).cross(points[tri[3]]-points[tri[1]]).normalized()
    surf.set_color(c*(.9+.1*normal.y))
    surf.set_normal(normal)
    for i in [1,3,2]: surf.add_vertex(points[tri[i]])
   for part in parts:
    var name_key=k+str(variant)+("" if part==0 else str(part))
    kit[name_key]=parts[part].commit()
   if k in ["tree","maple","peak","mountain","gold","water","wall","bridge"]:
    kit[k+"1"]=kit[k+"0"]
    kit[k+"2"]=kit[k+"0"]
    break
 add_child(cam)
 cam.current=true
 cam.add_child(view_model)
 view_model.rotation.y=.16
 preload("res://landscape.gd").new().setup(self)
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
 veil=mesh_node(PlaneMesh.new(),Vector3.UP*.07)
 veil.mesh.size=Vector2(108,62)
 var m = mat(Color.WHITE)
 m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.albedo_texture=ImageTexture.create_from_image(fog)
 veil.material_override=m
 veil.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

var fields=[]
var beacon
func field(index,p,r,col,progress,objective):
 if index==fields.size():
  var plane=PlaneMesh.new()
  var node=mesh_node(plane,Vector3.ZERO)
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var shader=ShaderMaterial.new()
  shader.shader=preload("res://telegraph.gdshader")
  node.material_override=shader
  fields.append(node)
 var obj=fields[index]
 obj.visible=true
 obj.position=pos(p,.12+index*.009)
 obj.scale=Vector3(r,1,r)
 obj.material_override.set_shader_parameter("tint",col)
 obj.material_override.set_shader_parameter("progress",progress)
 obj.material_override.set_shader_parameter("shrine",objective)

func draw_wall_preview(sections):
 for i in sections.size():
  if i==wall_ghosts.size():
   var ghost=mesh_node(kit["wall0"],Vector3.ZERO)
   ghost.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   ghost.material_override=ShaderMaterial.new()
   ghost.material_override.shader=preload("res://wall_preview.gdshader")
   wall_ghosts.append(ghost)
  var section=sections[i]
  var obj=wall_ghosts[i]
  obj.visible=true
  obj.position=pos(section.p)
  obj.material_override.set_shader_parameter("tint",Color("4fffc0") if section.free else Color("ff5148"))
 for i in range(sections.size(),wall_ghosts.size()): wall_ghosts[i].visible=false

func draw_fields(sim,me):
 draw_wall_preview(spell_preview.get("walls",[]))
 if not beacon:
  var crystal=CylinderMesh.new()
  crystal.radial_segments=5
  crystal.top_radius=0.
  crystal.bottom_radius=.46
  crystal.height=.81
  beacon=mesh_node(crystal,Vector3.ZERO)
  beacon.material_override=mat(Color.GOLD)
  beacon.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  beacon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var lower=mesh_node(crystal,Vector3.DOWN*.81,beacon)
  lower.rotation.x=PI
  lower.material_override=beacon.material_override
  lower.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var index=0
 var s=sim.shrine
 beacon.visible=me>=0 and s.owner<0 and sim.clock>=s.opens-10
 if beacon.visible:
  var col=Color("ffcc52")
  if absf(s.progress)>.01: col=Color("36eadf") if s.progress>0 else Color("ff6753")
  if s.contested: col=Color("ff9947")
  beacon.material_override.albedo_color=col
  beacon.position=pos(s.p,4.25+.21*sin(sim.clock*2.))
  beacon.rotation=Vector3(.1,sim.clock*1.8,.24)
  field(index,s.p,sim.SHRINE_RADIUS,col,absf(s.progress)/sim.HOLD_SECONDS,true)
  index+=1
 if me>=0:
  var team=sim.u[me].t
  if not spell_preview.is_empty():
   var preview=spell_preview
   if preview.walls:
    for section in preview.walls:
     field(index,section.p,sim.STATS.wall[5],Color("52ffbd") if section.free else Color("ff5148"),.5,true)
     index+=1
   else:
    field(index,preview.q,.68,Color("85dcff"),.35,true)
    index+=1
    if preview.site and sim.u[me].lineage!=sim.Wizard.Race.DWARF:
     field(index,preview.site.p,2.,Color("79ff8b"),.3,true)
     index+=1
  for slot in [1,5]:
   var owner=sim.u[slot]
   if owner.haven_until>sim.clock and (owner.t==team or sim.seen(owner.haven,team)):
    var hue=Color("55edcb") if owner.t==team else Color("ff7755")
    field(index,owner.haven,sim.Shooter.RADIUS,hue,(owner.haven_until-sim.clock)/5.,true)
    index+=1
  for strike in sim.strikes:
   var ally=sim.u[strike.source].t==team
   if not ally and not sim.seen(strike.p,team): continue
   var col=Color("53ddff") if ally else Color("ff3e15")
   field(index,strike.p,strike.r,col,1.-(strike.ends-sim.clock)/strike.duration,false)
   index+=1
  for id in 8:
   var a=sim.u[id]
   if a.recall>0 and (a.t==team or sim.seen(a.p,team)):
    field(index,a.p,1.65,Color.AQUAMARINE,1.-a.recall/sim.RECALL_SECONDS,true)
    index+=1
 for i in range(index,fields.size()): fields[i].visible=false

func render(sim,me,dt):
 draw_fields(sim,me)
 var menu = me<0
 var overhead=cam.projection==Camera3D.PROJECTION_ORTHOGONAL
 cam.environment.fog_enabled=not overhead
 cam.environment.fog_depth_end=111 if not menu else 106
 var t = 0 if menu else sim.u[me].t
 view_model.visible=not menu and me%4==1 and not sim.u[me].scope
 if view_model.visible:
  var a = sim.u[me]
  view_model.style(a,sim.clock)
  view_model.position=Vector3(.328,-.381+sin(sim.clock*11)*a.move.length()*.012,-.78+minf(.115,a.wait*.65))
 veil.visible=not menu
 fog_time-=dt
 if not menu and fog_time<=0:
  fog_time=.18
  fog.fill(Color(.04,.08,.17,.72))
  for b in sim.u.values():
   if b.t!=t or b.hp<=0: continue
   var r = sim.sight_radius(b)
   for j in range(-r,r+1):
    var w = int(sqrt(r*r-j*j))
    fog.fill_rect(Rect2i(int(b.p.x)+54-w,int(b.p.y)+31+j,w*2+1,1),Color.TRANSPARENT)
  veil.material_override.albedo_texture.update(fog)
 for id in models.keys():
  if not sim.u.has(id):
   models[id].queue_free()
   models.erase(id)
 for b in sim.u.values():
  var variant=b.t
  if b.k in REALMS:
   var race=preview_race if menu and preview_race>=0 else sim.crowns[b.t].race
   if b.k=="shooter": race=b.lineage
   variant+=2*race
  var model_key=b.k+str(variant)
  if b.has("camp"): model_key=sim.Guardians.MODELS[b.kind]
  if b.k=="treant" and b.get("school",-1)==sim.Wizard.Race.DWARF: model_key="golem"+str(b.t)
  if b.k in ["warrior","wizard"]:
   model_key=(MAGES if b.k=="wizard" else FIGHTERS)[b.lineage]+str(b.t)
   variant+=2*b.lineage
  if models.has(b.id) and models[b.id].get_meta("variant")!=variant:
   models[b.id].queue_free()
   models.erase(b.id)
  if not models.has(b.id):
   if b.k=="tree" and b.id%5<2: model_key="maple2"
   var node = mesh_node(kit[model_key],pos(b.p))
   node.set_meta("variant",variant)
   node.rotation.y=b.face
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
   if b.has("camp"):
    node.scale*=sim.Guardians.SIZES[b.kind]
    if b.kind!=4: guardian_crystals(node,sim.Guardians.COLORS[b.kind])
   if b.job==-2: node.scale*=1.4
   if b.id<8: node.scale*=1.43
   if b.k in ["warrior","wizard"]: node.scale*=fighter_size(b.lineage)
   if b.k=="treant" and b.has("school"): node.scale*=[.84,1.,1.,.62][b.school]
   if b.k in REALMS and b.k!="siege":
    if variant>=4: node.scale*=Vector3(1.09,.87,1.09)
    elif variant>=2: node.scale*=Vector3(.95,1.1,.95)
   models[b.id]=node
  var n = models[b.id]
  n.visible=b.hp>0 and (menu or b.t==t or b.k in sim.SITES or b.k=="palace" or sim.seen(b.p,t))
  if b.id==me and b.k=="shooter": n.visible=false
  if not menu and me%4==2 and sim.solid(b):
   var eye = Vector2(cam.position.x,cam.position.z)
   var nearest = Geometry2D.get_closest_point_to_segment(b.p,eye,sim.u[me].p)
   if nearest.distance_to(b.p)<b.r+1.25: n.visible=false
  if not menu and me%4==1 and b.t==t and b.p.distance_to(sim.u[me].p)<.95: n.visible=false
  if not n.visible: continue
  if b.k=="tree":
   # Orthographic projection puts the canopy about 3 m behind the trunk.
   var obscures=false
   if overhead and not menu:
    var shadow_end=b.p+Vector2(0,-4.2)
    for id in 8:
     var hero=sim.u[id]
     if hero.hp<=0 or hero.p.distance_squared_to(b.p)>49.: continue
     if hero.t!=t and not sim.seen(hero.p,t): continue
     var closest=Geometry2D.get_closest_point_to_segment(hero.p,b.p,shadow_end)
     if hero.p.distance_to(closest)<2.5:
      obscures=true
      break
   var target_scale=Vector3(.45,.12,.45) if obscures else Vector3.ONE
   n.scale=n.scale.lerp(target_scale*(.89+.035*(b.id%6)),minf(1.,dt*16.))
  var goal = pos(b.p)
  if goal.distance_to(n.position)>5: n.position=goal
  var walking=n.position.distance_to(goal)>.07
  var leader=b.has("camp") and b.kind!=4
  if leader:
   var orbit=n.get_node("Orbit")
   var casting=b.casting>sim.clock
   orbit.position.y=(2.4+.16*sin(sim.clock*3.))/n.scale.y
   orbit.rotation.y=sim.clock*1.7
   orbit.scale=Vector3.ONE*(1.55 if casting else .85)/n.scale.y
  if n.get_child_count()==(4 if leader else 3):
   var stride=sin(sim.clock*13+b.id)*.79 if walking else 0.
   for leg in 2:
    var pivot=n.get_child(leg)
    pivot.rotation.x=lerpf(pivot.rotation.x,stride*(1-2*leg),minf(1,dt*21))
   if walking: goal.y=abs(stride)*.045
   n.get_child(2).position.y=.032/n.scale.y-n.position.y/n.scale.y
  elif walking: goal.y=abs(sin(sim.clock*10+b.id))*.05
  n.position=n.position.lerp(goal,minf(1,dt*20))
  if b.k in sim.SITES: n.rotation.y=b.id*2.4
  else: n.rotation.y=lerp_angle(n.rotation.y,b.face,1. if menu or b.k in sim.BASES else minf(dt*16,1.))
  if b.k=="warrior":
   var swing=sin(PI*clampf((b.swing_until-sim.clock)/.27,0.,1.))
   n.rotation.x=lerpf(n.rotation.x,.23*swing,minf(dt*24,1.))
  n.material_overlay=flash if b.hit>0 else null
 for e in sim.effects:
  if menu or not sim.seen(e[1],t): continue
  var obj
  if e[3]>0:
   var plane=PlaneMesh.new()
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
  elif e[2]>0:
   var a=1.-e[1]/.61
   e[0].material_override.set_shader_parameter("age",a)
   for j in e[0].get_child_count():
    var shard=e[0].get_child(j)
    var dir=Vector2.from_angle(j*2.4)
    shard.position=pos(dir*e[2]*(.12+.85*a),4*a*(1.-a)*(1.+j%5*.34))
    shard.rotation.z=a*6+j
    shard.scale=Vector3.ONE*(1.-a)

func fighter_size(race):
 return [Vector3.ONE,Vector3(.94,1.07,.94),Vector3(1.18,.84,1.18),Vector3(1.12,1.04,1.12)][race]

func showcase(race,team,time,mage=false):
 if champion: champion.visible=race>=0
 if race<0: return
 var model=(MAGES if mage else FIGHTERS)[race]+str(team)
 if featured!=model:
  featured=model
  if champion: champion.queue_free()
  champion=Node3D.new()
  cam.add_child(champion)
  var key=model
  for suffix in ["","-1","1"]:
   var piece=mesh_node(kit[key+suffix],Vector3.ZERO,champion)
   piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   piece.scale=fighter_size(race)
  for j in 3:
   var base=CylinderMesh.new()
   base.radial_segments=12
   base.top_radius=1.06+j*.045
   base.bottom_radius=base.top_radius+.04
   base.height=[.1,.04,.14][j]
   base.material=mat([Color("32435a"),preload("res://warrior.gd").COLORS[race],Color("142539")][j])
   var disc=mesh_node(base,Vector3.DOWN*[.05,.12,.21][j],champion)
   disc.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var viewport_size=get_viewport().get_visible_rect().size
 var anchor=Vector2(viewport_size.x*.5+266,(viewport_size.y-334)*.78)
 champion.global_position=cam.project_position(anchor,4.)
 var profile=[.63,.59,.72,.61] if mage else [.75,.68,.82,.68]
 champion.scale=Vector3.ONE*profile[race]*minf(1.,900./viewport_size.y)
 champion.rotation=Vector3(.18,-.35+.32*sin(time*.63),0)

func sparks(parent,c,r):
 var shape=PrismMesh.new()
 shape.size=Vector3(.13,.28,.105)
 shape.material=mat(c.lightened(.29))
 shape.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 for j in mini(int(r*5),28):
  var shard=mesh_node(shape,Vector3.ZERO,parent)
  shard.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func point(pixel):
 var origin = cam.project_ray_origin(pixel)
 var ray = cam.project_ray_normal(pixel)
 var v = origin+ray*(origin.y/maxf(.001,-ray.y))
 return Vector2(v.x,v.z)
