extends Node3D

const W=preload("res://sim/warrior.gd")
var barrier=Node3D.new()
var ward=ShaderMaterial.new()
var axes=Node3D.new()
var handles=[]
var wake=StandardMaterial3D.new()
var ghost=StandardMaterial3D.new()
var parts=[]
var spectral=false
var dance_start=0.
var dance_end=-1.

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
 ward.shader=preload("res://render/shaders/ward.gdshader")
 shape(barrier,pane,Vector3.ZERO,ward)
 for side in [-1,1]: axe(side)
 sweep_trail()

# One static strip for both arcs. The fade follows angular speed without
# emitting particles or rebuilding geometry while the ability is active.
func sweep_trail():
 var mesh=ImmediateMesh.new()
 mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
 for side in [-1,1]:
  for j in 18:
   for uv in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
    var u=(j+uv.x)/18.
    var radius=lerpf(2.53+.44*u,3.25,uv.y)
    var point=Vector3(radius*side,0.,0.).rotated(Vector3.UP,-.12-1.62*u)
    mesh.surface_set_color(Color(1.,.51+.33*uv.y,.13+.32*uv.y,(1.-u)*(1.-u)*(.12+.73*uv.y)))
    mesh.surface_add_vertex(point+Vector3.UP*(1.48+.12*sin(PI*u)*side))
 mesh.surface_end()
 wake.vertex_color_use_as_albedo=true
 wake.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 wake.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 wake.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
 wake.cull_mode=BaseMaterial3D.CULL_DISABLED
 shape(axes,mesh,Vector3.ZERO,wake)

func axe(side):
 var shaft=CylinderMesh.new()
 shaft.height=2.1
 shaft.top_radius=.065
 shaft.bottom_radius=.048
 var wood=material(Color("75412a"))
 wood.emission_energy_multiplier=.08
 var handle=shape(axes,shaft,Vector3(side*1.95,1.48,0),wood)
 handle.rotation.z=PI*.5
 handles.append(handle)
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
    var pitch=.62*side
    mesh.surface_set_normal(Vector3.UP.rotated(Vector3.RIGHT,pitch))
    var edge=Vector3((2.81+width*(2.*t-1.))*side,0.,sign_z*z)
    mesh.surface_add_vertex(edge.rotated(Vector3.RIGHT,pitch)+Vector3.UP*1.48)
 mesh.surface_end()
 var steel=material(Color("ad7242"))
 steel.metallic=.67
 steel.roughness=.26
 steel.emission_energy_multiplier=.29
 steel.cull_mode=BaseMaterial3D.CULL_DISABLED
 shape(axes,mesh,Vector3.ZERO,steel)

# Arm span varies between lineages. Anchor each prop to the solved hand
# rather than the unreachable target on the far side of the arc.
func attach_grips(model):
 var local=axes.global_transform.affine_inverse()*model.rig.global_transform
 for i in 2:
  var hand=model.bones.RightHand if i==0 else model.bones.LeftHand
  var grip=local*model.rig.get_bone_global_pose(hand).origin
  var tip=Vector3(-2.87 if i==0 else 2.87,1.48,0.)
  var axis=grip.direction_to(tip)
  var base=grip-axis*.105
  var rotation=Basis(Quaternion(Vector3.UP,axis))
  var length=base.distance_to(tip)
  handles[i].transform=Transform3D(rotation.scaled_local(Vector3(1.,length/2.1,1.)),base.lerp(tip,.5))

func update(actor,b,now,between=0.):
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
  var t=clampf(W.DANCE-(b.dance_until-now)+between,0.,W.DANCE)
  if dance_end!=b.dance_until:
   dance_end=b.dance_until
   dance_start=actor.rotation.y
  var extend=smoothstep(0.,.28,t)*(1.-smoothstep(W.DANCE-.22,W.DANCE,t))
  wake.albedo_color=Color(1.,.8,.51,extend*(.11+.77*t/W.DANCE))
  var spin=TAU*(.33*t+.23*t*t)
  actor.rotation.y=dance_start+spin
  var dip=.12*sin(TAU*2.*t)*extend-.34*(1.-extend)
  axes.rotation.z=.115*extend*sin(spin-.23)
  axes.scale.x=.55+.45*extend
  # Bank around the grips, not around the ground under the actor.
  axes.position=Vector3.UP*(1.48+dip)-axes.basis.y*1.48
  if actor.champion_rig:
   actor.champion_rig.pivot_step(spin,extend)
   var reach=1.95*axes.scale.x/actor.scale.x
   var height=(1.48+dip)/actor.scale.y
   var bank=.98*sin(axes.rotation.z)/actor.scale.y
   actor.champion_rig.reach("Right",Vector3(-reach,height-bank,0))
   actor.champion_rig.reach("Left",Vector3(reach,height+bank,0))
   attach_grips(actor.champion_rig)
  else:
   for i in actor.arms.size(): actor.arms[i].rotation=Vector3(0,0,(2*i-1)*1.47)
 if actor.champion_rig:
  for prop in actor.champion_rig.equipment: prop.visible=not axes.visible
 var shadow=alive and b.get("shadow_until",0.)>now
 if shadow!=spectral:
  spectral=shadow
  for part in parts: part[0].material_override=ghost if shadow else part[1]
