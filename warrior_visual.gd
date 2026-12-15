extends Node3D

const W=preload("res://warrior.gd")
var barrier=Node3D.new()
var ward=ShaderMaterial.new()
var axes=Node3D.new()
var ghost=StandardMaterial3D.new()
var parts=[]
var spectral=false

static func material(color):
 var m=StandardMaterial3D.new()
 m.albedo_color=color
 m.emission_enabled=true
 m.emission=color
 m.emission_energy_multiplier=.45
 if color.a<1.:
  m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  m.cull_mode=BaseMaterial3D.CULL_DISABLED
 return m

func shape(parent,mesh,point,mat):
 var node=MeshInstance3D.new()
 node.mesh=mesh
 node.material_override=mat
 node.position=point
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(node)
 return node

func setup(actor):
 for part in actor.find_children("*","MeshInstance3D",true,false):
  if part.mesh and part.get_parent()!=actor: parts.append([part,part.material_override])
 ghost=material(Color("25104ab0"))
 ghost.rim_enabled=true
 ghost.rim=1.
 ghost.rim_tint=.5
 actor.add_child(self)
 scale=Vector3.ONE/actor.scale
 add_child(barrier)
 add_child(axes)
 var pane=QuadMesh.new()
 pane.size=Vector2(W.WIDTH*2.,2.9)
 ward.shader=preload("res://ward.gdshader")
 shape(barrier,pane,Vector3.ZERO,ward)
 for side in [-1,1]: axe(side)

func axe(side):
 var shaft=CylinderMesh.new()
 shaft.height=2.1
 shaft.top_radius=.065
 shaft.bottom_radius=.048
 shape(axes,shaft,Vector3(side*1.95,1.48,0),material(Color("a65d2b"))).rotation.z=PI*.5
 var mesh=ImmediateMesh.new()
 mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
 # Two swept, flared edges in the horizontal plane.
 for sign_z in [-1,1]:
  for j in 12:
   var u=j/12.
   var v=(j+1)/12.
   for pair in [[u,0],[v,0],[v,1],[u,0],[v,1],[u,1]]:
    var t=pair[0]
    var width=lerpf(.19,.55,pair[1])
    var z=lerpf(.035,.48+.18*sin(PI*t),pair[1])
    mesh.surface_set_normal(Vector3.UP)
    mesh.surface_add_vertex(Vector3((2.81+width*(2.*t-1.))*side,1.48,sign_z*z))
 mesh.surface_end()
 var steel=material(Color("cf8442"))
 steel.cull_mode=BaseMaterial3D.CULL_DISABLED
 shape(axes,mesh,Vector3.ZERO,steel)

func update(actor,b,now):
 var alive=b.hp>0
 barrier.visible=alive and b.get("guard_until",0.)>now
 if barrier.visible:
  ward.set_shader_parameter("remaining",clampf((b.guard_until-now)/W.GUARD_TIME,0.,1.))
  ward.set_shader_parameter("impact",clampf(b.get("hit",0.)/.13,0.,1.))
  var dir=b.guard_dir
  barrier.rotation.y=atan2(dir.x,dir.y)-actor.rotation.y
  barrier.position=Vector3(0,1.45,.85).rotated(Vector3.UP,barrier.rotation.y)
 axes.visible=alive and b.get("dance_until",0.)>now
 if axes.visible:
  var t=W.DANCE-(b.dance_until-now)
  actor.rotation.y=TAU*(.33*t+.23*t*t)
  if actor.champion_rig:
   var reach=1.95/actor.scale.x
   var height=1.48/actor.scale.y
   actor.champion_rig.reach("Right",Vector3(-reach,height,0))
   actor.champion_rig.reach("Left",Vector3(reach,height,0))
  else:
   for i in actor.arms.size(): actor.arms[i].rotation=Vector3(0,0,(2*i-1)*1.47)
 if actor.champion_rig:
  for prop in actor.champion_rig.equipment: prop.visible=not axes.visible
 var shadow=alive and b.get("shadow_until",0.)>now
 if shadow!=spectral:
  spectral=shadow
  for part in parts: part[0].material_override=ghost if shadow else part[1]
