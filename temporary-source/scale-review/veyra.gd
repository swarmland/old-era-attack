extends Node3D

# Pivots are in the Blender model's local coordinates. All five surfaces
# share one material per animal, including its hit response.
var skin:ShaderMaterial
var body:MeshInstance3D
var skull:Node3D
var jaw:Node3D
var wings=[]
var small=false
const NECK=Vector3(0,4.19,1.89)
const HINGE=Vector3(0,3.96,2.32)

func joint(world,parent,pivot,mesh):
 var hinge=Node3D.new()
 parent.add_child(hinge)
 hinge.position=pivot
 var part=world.mesh_node(mesh,-pivot,hinge)
 part.material_override=skin
 part.extra_cull_margin=.7
 return hinge

func assemble(world,hatchling):
 small=hatchling
 skin=world.scales.duplicate()
 body=world.mesh_node(world.kit.dragon0,Vector3.ZERO,self)
 body.material_override=skin
 body.extra_cull_margin=.8
 skull=joint(world,body,NECK,world.kit.dragon08)
 jaw=joint(world,skull,HINGE,world.kit.dragon09)
 jaw.position-=NECK
 for side in [-1,1]:
  wings.append(joint(world,body,Vector3(side,2.48,0),world.kit["dragon0"+str(side*7)]))
 if small: body.scale*=.21

func pose(sim,b):
 var t=sim.clock
 var beat=t*(8. if small else 1.61)+b.id
 var surge=0.
 if small:
  body.position.y=sim.Dragon.height(b,t)-.48
  body.rotation.x=-.026+.062*cos(beat)
  body.rotation.z=.19*sin(t*1.4+b.phase)
 elif sim.raid.fight:
  surge=smoothstep(.015,.38,b.wait)*(1.-smoothstep(1.14,2.,b.wait))
 skin.set_shader_parameter("breath",surge)
 skin.set_shader_parameter("fury",float(not small and sim.raid.angry))
 skin.set_shader_parameter("impact",clampf(b.hit/.13,0.,1.))
 var inhale=sin(t*2.18)
 skull.position=NECK+Vector3(.084*sin(t*1.43),.064*inhale-.19*surge,.074*inhale+.21*surge)
 skull.rotation=Vector3(.061+.061*sin(t*1.68)+.19*surge,.097*sin(t*1.26),.049*sin(t*1.8))
 jaw.rotation.x=.118+.035*inhale+.36*surge
 for i in 2:
  var flap=sin(beat+.074*i)
  var side=2*i-1
  var sweep=(flap+.18*(1.-flap*flap))*(.69 if small else .109)
  wings[i].rotation=Vector3(.054*cos(beat),-side*.136*flap,side*(sweep+.13*surge))
 return skull.global_transform*(Vector3(0,3.93-.29*surge,3.89)-NECK)
