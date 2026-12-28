extends Node3D
var g
func _ready(): play.call_deferred()
func snap(key):
 g.hud.queue_redraw()
 print("DRAW ",key)
 await RenderingServer.frame_post_draw
 JavaScriptBridge.get_interface("window").snap(key,Marshalls.raw_to_base64(get_viewport().get_texture().get_image().save_png_to_buffer()))
 await get_tree().process_frame
func play():
 g=load("res://main.tscn").instantiate()
 add_child(g)
 print("READY")
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.graphics_notice=0
 var shots=[
  ["first",1,Vector2(33.,-2.),.086,-PI*.5,33.],
  ["hero",0,Vector2(33.,-2.),-.1,0.,33.],
  ["army",3,Vector2(33.,-2.),-.1,0.,26.]]
 for scene in shots:
  if g.me>=0: g.reset()
  g.pick=scene[1]
  g.start("solo",false)
  g.address.hide()
  g.world.showcase(-1,0,0.,0)
  var p=scene[2]
  var key=scene[0]
  var m=g.sim
  m.u[g.me].p=p+Vector2(-7.,-.45) if key=="first" else p
  m.u[g.me].goal=m.u[g.me].p
  g.pitch=scene[3]
  g.yaw=scene[4]
  g.focus=p
  g.zoom=scene[5]
  g.hud.visible=false
  var troops=[]
  for i in 16:
   var side=i%2
   var point=p+Vector2((1. if side else -1.)*(1.2+2.*(i/8)),(i/2%4-2)*1.87)
   troops.append(m.spawn("cavalry" if i<8 else "soldier",side,point))
  m.crowns[0].summit={p=p+Vector2(1.,-4.),ends=30.}
  for j in 12:
   g.camera(.016)
   g.world.render(m,g.me,.016)
   m.effects.clear()
  measure(troops,key+"crest")
  await snap(key+"crest")
  m.crowns[0].summit.p=p+Vector2(-3.,1.5)
  for j in 12:
   g.camera(.016)
   g.world.render(m,g.me,.016)
  measure(troops,key+"bank")
  await snap(key+"bank")
  var groups=[]
  for b in troops.slice(8):
   var model=g.world.models[b.id].champion_rig
   var rig=model.rig
   var ids=[model.bones.LeftFoot,model.bones.RightFoot,model.bones.LeftToeBase,model.bones.RightToeBase]
   var soles=[]
   for surface in model.mesh.mesh.get_surface_count():
    for points in shoe_vertices({body=model.mesh,rig=rig,hooves=ids},surface): soles.append_array(points)
   groups.append(soles)
  var goals=[]
  for troop in troops: goals.append(troop.p+Vector2(2.5,-5.))
  for j in 18:
   for i in troops.size(): m.walk(troops[i],goals[i],.04,3.3 if troops[i].k=="cavalry" else 2.1)
   m.clock+=.04
   g.camera(.04)
   g.world.render(m,g.me,.04)
   for k in 8:
    var b=troops[8+k]
    var actor=g.world.models[b.id]
    var rig=actor.champion_rig.rig
    var gap=sole_gap(rig,groups[k],g.world.arcana)
    var pixel=g.world.cam.unproject_position(actor.position)
    print("SOLE ",j," ",k," ",gap," ",actor.pace," ",actor.rotation.y," ",pixel)
  print("MARCH ",key," ",troops[0].p," ",troops[1].p," ",m.clock)
  await snap(key+"march")
 g.queue_free()
 await get_tree().process_frame
 get_tree().quit()
func shoe_vertices(mount,surface=0):
 var mesh=mount.body.mesh.surface_get_arrays(surface)
 var points=mesh[Mesh.ARRAY_VERTEX]
 var bones=mesh[Mesh.ARRAY_BONES]
 var weights=mesh[Mesh.ARRAY_WEIGHTS]
 var stride=int(bones.size()/points.size())
 var skin=mount.body.skin
 var joints=PackedInt32Array()
 for bind in skin.get_bind_count():
  var bone=mount.rig.find_bone(skin.get_bind_name(bind))
  joints.append(bone if bone>=0 else skin.get_bind_bone(bind))
 var shoes=[[],[],[],[]]
 for i in points.size():
  var slot=mount.hooves.find(joints[bones[i*stride]])
  if slot<0: continue
  var influences=[]
  for j in stride:
   var index=i*stride+j
   if weights[index]<.0001: continue
   var bind=bones[index]
   influences.append([joints[bind],skin.get_bind_pose(bind)*points[i],weights[index]])
  shoes[slot].append(influences)
 return shoes

func sole_gap(rig,vertices,terrain):
 var result=INF
 for vertex in vertices:
  var point=Vector3.ZERO
  for influence in vertex:
   point+=(rig.global_transform*rig.get_bone_global_pose(influence[0])*influence[1])*influence[2]
  result=minf(result,point.y-terrain.support(Vector2(point.x,point.z)))
 return result


func measure(troops,key):
 for i in 8:
  var actor=g.world.models[troops[i].id]
  var horse=actor.champion_rig.steed
  var terrain=g.world.arcana
  var p=Vector2(actor.position.x,actor.position.z)
  var d=Vector2(cos(actor.rotation.y),-sin(actor.rotation.y))*.5
  var grade=terrain.height(p+d)-terrain.height(p-d)
  var base=Vector2(cos(troops[i].face),-sin(troops[i].face))*.5
  var straight=terrain.height(p+base)-terrain.height(p-base)
  var errors=[]
  for foot in shoe_vertices(horse): errors.append(sole_gap(horse.rig,foot,terrain))
  print("SHOE ",key," ",i," ",snappedf(straight,.01)," ",snappedf(grade,.01)," ",snappedf(actor.rotation.y,.01)," ",errors)
