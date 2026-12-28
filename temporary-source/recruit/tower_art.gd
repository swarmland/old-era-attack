extends RefCounted

const Crew=preload("res://garrison.gd")
const Gait=preload("res://gait.gd")
var rim:MultiMesh

func setup(world,node,b,variant):
 if not rim:
  var stone=BoxMesh.new()
  stone.size=Vector3(.44,.43,.32)
  stone.material=world.mat(Color("bfad97"))
  rim=MultiMesh.new()
  rim.transform_format=MultiMesh.TRANSFORM_3D
  rim.mesh=stone
  rim.instance_count=10
  for i in rim.instance_count:
   var turn=Basis(Vector3.UP,i*TAU/rim.instance_count)
   rim.set_instance_transform(i,Transform3D(turn,turn*Vector3(0,Crew.DECK+.19,1.08)))
 var blocks=MultiMeshInstance3D.new()
 blocks.multimesh=rim
 node.add_child(blocks)
 var archer=Gait.new()
 archer.name="Sentry"
 node.add_child(archer)
 archer.assemble(world,"archer"+str(variant),b.id)
 archer.position.y=Crew.DECK
 archer.scale=Vector3.ONE*1.08/node.scale

func update(node,b,dt,flash):
 var archer=node.get_node("Sentry")
 archer.visible=Crew.staffed(b)
 if not archer.visible: return
 archer.rotation.y=b.face
 archer.pose({k="archer",wait=b.wait,hit=b.crew.hit},Vector3.ZERO,dt,flash if b.crew.hit>0 else null)
