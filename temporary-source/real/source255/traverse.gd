extends SceneTree
var g
func _initialize(): play.call_deferred()
func play():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 print("READY")
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.graphics_notice=0
 var shots=[
  ["first",1,Vector2(33.,-2.),.086,-PI*.5,33.],
  ["hero",0,Vector2(33.,-2.),-.1,0.,33.],
  ["army",3,Vector2(33.,-2.),-.1,0.,26.]]
 for trial in 7:
  var scene=shots[0]
  if scene[0]!="first": continue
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

  m.crowns[0].summit.p=p+Vector2(-3.+.87*trial,1.5-.84*trial)
  for j in 12:
   g.camera(.016)
   g.world.render(m,g.me,.016)
  var boots={}
  for troop in troops:
   if troop.k!="soldier": continue
   var c=g.world.models[troop.id].champion_rig
   var contact=[]
   for j in c.mesh.mesh.get_surface_count():
    var shoes=shoe_vertices({body=c.mesh,rig=c.rig,hooves=[c.bones.LeftFoot,c.bones.RightFoot,c.bones.LeftToeBase,c.bones.RightToeBase]},j)
    for vertices in shoes: contact.append_array(vertices)
   boots[troop.id]=contact
  var goals=[]
  for troop in troops: goals.append(troop.p+Vector2(2.5,-5.).rotated(trial*.76))
  for j in 18:
   for i in troops.size(): m.walk(troops[i],goals[i],.04,3.3 if troops[i].k=="cavalry" else 2.1)
   m.clock+=.04
   g.camera(.04)
   g.world.render(m,g.me,.04)
   for troop in troops:
    if not boots.has(troop.id): continue
    var a=g.world.models[troop.id]
    var c=a.champion_rig
    var gap=sole_gap(c.rig,boots[troop.id],g.world.arcana)
    print("BOOT ",trial," ",troop.id," ",j," ",gap," ",a.pace," ",a.position.y," ",a.visible)
 g.queue_free()
 await process_frame
 quit()
func shoe_vertices(mount,index_surface):
 var mesh=mount.body.mesh.surface_get_arrays(index_surface)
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

