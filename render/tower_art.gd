extends RefCounted

const Crew=preload("res://sim/garrison.gd")
const Gait=preload("res://render/gait.gd")
const Parapet=preload("res://render/parapet.gd")
var crowns=[]

func setup(world,node,b,variant):
 if crowns.is_empty():
  for detailed in [false,true]:
   crowns.append(Parapet.new().build(node.mesh.surface_get_material(0),detailed))
 world.mesh_node(crowns[0],Vector3.ZERO,node).name="Parapet"
 var archer=Gait.new()
 archer.name="Sentry"
 node.add_child(archer)
 archer.assemble(world,"archer"+str(variant),b.id)
 archer.position.y=Crew.DECK
 archer.scale=Vector3.ONE*1.08/node.scale

func update(node,b,dt,flash,detailed):
 var rim=node.get_node("Parapet")
 var crown=crowns[int(detailed)]
 if rim.mesh!=crown: rim.mesh=crown
 var archer=node.get_node("Sentry")
 archer.visible=Crew.staffed(b)
 if not archer.visible: return
 archer.rotation.y=b.face
 archer.pose({k="archer",wait=b.wait,hit=b.crew.hit},Vector3.ZERO,dt,flash if b.crew.hit>0 else null)
