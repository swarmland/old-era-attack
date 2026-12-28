extends RefCounted
const Dragon=preload("res://.tmp/reuse/original/dragon.gd")
# One instanced draw per blend geometry. Per-particle paths run on the GPU.
const BURSTS=[6,12,18,24]
const TRAILS=[12,28,44,64]
var bursts=[]
var trails=[]
var cloud:MultiMesh
var lines:MultiMesh
var variant=[]
var serial=0

func cards(count,shader,noise):
 var s=SurfaceTool.new()
 s.begin(Mesh.PRIMITIVE_TRIANGLES)
 var mat=ShaderMaterial.new()
 mat.shader=shader
 if noise: mat.set_shader_parameter("noise_map",noise)
 s.set_material(mat)
 for i in count:
  for uv in [Vector2.ZERO,Vector2.DOWN,Vector2.ONE,Vector2.ONE,Vector2.RIGHT,Vector2.ZERO]:
   s.set_uv(uv)
   s.set_uv2(Vector2(i,0))
   s.add_vertex(Vector3(uv.x-.5,uv.y-.5,0))
 return s.commit()

func batch(world,mesh,count):
 var m=MultiMesh.new()
 m.transform_format=MultiMesh.TRANSFORM_3D
 m.use_colors=true
 m.use_custom_data=true
 m.mesh=mesh
 m.instance_count=count
 m.visible_instance_count=0
 m.custom_aabb=AABB(Vector3(-130,-12,-85),Vector3(260,40,170))
 var node=MultiMeshInstance3D.new()
 node.multimesh=m
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 world.add_child(node)
 return m

func setup(world,noise):
 for n in [2,14,28,46]: variant.append(cards(n,preload("res://pulse.gdshader"),noise))
 cloud=batch(world,variant.back(),BURSTS.back())
 lines=batch(world,cards(1,preload("res://tracer.gdshader"),null),TRAILS.back())

func animate(pool,batch_mesh,limit,dt,duration):
 while pool.size()>limit: pool.pop_front()
 for i in range(pool.size()-1,-1,-1):
  pool[i].time+=dt
  if pool[i].time>=duration: pool.remove_at(i)
 batch_mesh.visible_instance_count=pool.size()
 for i in pool.size():
  var e=pool[i]
  batch_mesh.set_instance_transform(i,e.pose)
  batch_mesh.set_instance_color(i,e.tint)
  batch_mesh.set_instance_custom_data(i,Color(e.time/duration,e.seed,e.flame,1))

func render(world,events,dt,menu,tier):
 if menu:
  trails.clear()
  bursts.clear()
 elif not events.is_empty():
  var shots=0
  var blasts=0
  for e in events:
   if blasts>=BURSTS[tier] and shots>=TRAILS[tier]: break
   if e[3]>0 and blasts>=BURSTS[tier]: continue
   if e[3]<=0 and shots>=TRAILS[tier]: continue
   if not world.in_sight(e[1]): continue
   var radius=e[3]
   var p=world.pos(e[1],.13)
   var pose=Transform3D.IDENTITY
   var pool=bursts
   var flame=0.
   if radius>0:
    pose.origin=p
    pose.basis=Basis.from_scale(Vector3.ONE*radius)
   else:
    pool=trails
    var start=world.pos(e[0],1.24)
    var end=world.pos(e[1],1.24)
    if e[2]==Dragon.FIRE and e[0]==Dragon.DEN:
     if world.dragon_mouth==Vector3.ZERO: continue
     flame=1.
     start=world.dragon_mouth
     end.y=.36
    if start.distance_squared_to(end)<.0025: continue
    pose.origin=(start+end)*.5
    pose.basis=Basis.looking_at(end-start).scaled_local(Vector3(1,1,start.distance_to(end)))
   serial+=1
   pool.append({flame=flame,pose=pose,tint=e[2],time=0.,seed=fmod(serial*.618,1.)})
   if radius>0: blasts+=1
   else: shots+=1
 if cloud.mesh!=variant[tier]: cloud.mesh=variant[tier]
 animate(bursts,cloud,BURSTS[tier],dt,.83)
 animate(trails,lines,TRAILS[tier],dt,.14)
 events.clear()
