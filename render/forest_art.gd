extends RefCounted
const Forest=preload("res://sim/forest.gd")
const Roster=preload("res://sim/roster.gd")
var showers={}

# Bake all tendrils and leaves into a single static surface per patch.
static func ribbon(mesh,p,q,width,col):
 var edge=Vector3.UP.cross(q-p).normalized()*width
 for v in [p-edge,p+edge,q+edge,p-edge,q+edge,q-edge]:
  mesh.surface_set_color(col)
  mesh.surface_add_vertex(v)

static func vines(world,b):
 var root=world.mesh_node(world.kit["treant"+str(b.t)],world.pos(b.p))
 var heart=SphereMesh.new()
 heart.radius=.36
 heart.height=.96
 var glow=world.mat(Color("a5ff76") if b.t==0 else Color("ff7542"))
 glow.emission_enabled=true
 glow.emission=glow.albedo_color
 heart.material=glow
 world.mesh_node(heart,Vector3.UP*1.4,root)
 var mesh=ImmediateMesh.new()
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,mat)
 var outline=b.outline
 var color=Color("87c55d") if b.t==0 else Color("f19063")
 for i in outline.size():
  var p=world.pos(outline[i]-b.p,.13)
  var q=world.pos(outline[(i+1)%outline.size()]-b.p,.13)
  ribbon(mesh,p,q,.05,color)
 for i in 24:
  var index=i*outline.size()/24.
  var end=outline[int(index)].lerp(outline[(int(index)+1)%outline.size()],fmod(index,1.))-b.p
  var last=Vector3.UP*.13
  for j in range(1,13):
   var t=j/12.
   var point=world.pos(end.rotated(.24*sin(t*6.+i)*(1.-t))*t,.12+.06*sin(j+i))
   ribbon(mesh,last,point,.035+.07*(1.-t),Color("43612d") if i%2 else Color("6c9735"))
   if j%2==1:
    var leaf=(point-last).normalized().rotated(Vector3.UP,1.1)*.38+Vector3.UP*.14
    ribbon(mesh,point,point+leaf,.082,color if j%3 else Color("a5c74f"))
   last=point
 mesh.surface_end()
 world.mesh_node(mesh,Vector3.ZERO,root).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 return root

func weather(world,sim,team,menu):
 for side in 2:
  var mage=sim.u[Roster.slot(side,Roster.WIZARD)]
  var cue=Forest.shower(mage)
  var visible=not menu and cue and (side==team or (world.sight.detects(mage) and world.in_sight(cue.p)))
  if not visible:
   if showers.has(side):
    showers[side].emitting=false
    showers[side].get_node("Mist").visible=false
   continue
  var rest=cue.rest
  if not showers.has(side):
   var rain=CPUParticles3D.new()
   rain.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE
   rain.lifetime=.88
   rain.initial_velocity_min=1.
   rain.initial_velocity_max=2.
   rain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   var drop=SphereMesh.new()
   drop.radial_segments=5
   drop.rings=2
   drop.radius=.009
   drop.height=.42
   drop.material=world.mat(Color.WHITE)
   drop.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
   drop.material.vertex_color_use_as_albedo=true
   rain.mesh=drop
   world.add_child(rain)
   var mist=PlaneMesh.new()
   mist.size=Vector2.ONE*2.25
   mist.material=ShaderMaterial.new()
   mist.material.shader=preload("res://render/shaders/healing_mist.gdshader")
   var canopy=world.mesh_node(mist,Vector3.ZERO,rain)
   canopy.name="Mist"
   canopy.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   showers[side]=rain
  var cloud=showers[side]
  var count=70 if world.detail==0 else 240
  if cloud.amount!=count: cloud.amount=count
  var radius=cue.r
  cloud.position=world.pos(cue.p,.18 if rest else 4.6)
  cloud.scale=Vector3(radius,.4,radius)
  cloud.emission_sphere_radius=1.
  cloud.get_node("Mist").visible=not rest
  cloud.direction=Vector3.UP if rest else Vector3.DOWN
  cloud.gravity=Vector3.UP*(9. if rest else -34.)
  cloud.color=Color("aeff86") if rest else Color("92f9ff")
  cloud.emitting=true

static func preview(h,sim,a):
 var spell=a.spell
 var view=h.game.world.spell_preview
 var cam=h.game.world.cam
 var path=h.game.stroke
 if spell.has("outline") or (path.size() and not spell):
  var zone=spell if spell else Forest.patch(sim,a,view.q,path)
  var points=PackedVector2Array()
  for p in zone.outline:
   var pos=h.game.world.pos(p,.18)
   if cam.is_position_behind(pos): return
   points.append(cam.unproject_position(pos))
  var tint=Color("acf883")
  h.draw_colored_polygon(points,Color(tint,.15))
  points.append(points[0])
  h.draw_polyline(points,tint,2.,true)
  return
 if spell or h.focused() or (not a.ranks[2] and not a.ranks[3]): return
 var nearby=a.ranks[2]>0 and Forest.sanctuary(sim,a.p)
 var trees=Forest.forest(sim,view.q) if a.ranks[3]>0 else []
 var y=h.passive_y(a)
 h.frame(18,y,259,41)
 h.keycap(28,y+10,"F")
 h.glyph("check" if nearby else "lock",71,y+20,h.GOLD if nearby else h.FAINT,.8)
 h.keycap(115,y+10,"R")
 h.glyph("tree" if a.ranks[3] else "lock",159,y+20,Color("a4e48a"),.85)
 h.label(188,y+27,str(trees.size()),16,h.IVORY,h.bold)
 h.explain(Rect2(18,y,259,41),"Forest magic","F needs a tree or water within 6 m. Hold right click to preview the trees R will awaken.")
 if view.get("raising",false):
  for tree in trees:
   var point=h.game.world.pos(tree.p,.35)
   if not cam.is_position_behind(point):
    var at=cam.unproject_position(point)
    h.diamond(at.x,at.y,9,Color("b4ff75"))
