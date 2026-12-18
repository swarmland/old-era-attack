extends SceneTree
# Matched turntable poses, using the game's own meshes, materials and light.
const GROUPS={
 "warriors":["warrior0","sun_knight0","stonewarden0","reaver0"],
 "wizards":["wizard0","archon0","geomancer0","stormbinder0"],
 "kings":["king0","king2","king4"],
 "shooters":["shooter0","shooter2","shooter4"],
 "army":["villager1","soldier1","archer1","guard2"],
 "riders":["cavalry1","scout1"],
 "household":["lionguard0","dawnwatch1","sunforge0"],
 "guardians":["warden2","treant2","golem2","tidecaller2"]
}

func _initialize(): capture.call_deferred()

func capture():
 var world=preload("res://render/world.gd").new()
 root.add_child(world)
 world.view_model.visible=false
 world.veil.visible=false
 var cam=world.cam
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 cam.fov=30
 var args=OS.get_cmdline_user_args()
 if "potato" in args: world.quality(0)
 var path="res://.tmp/cast/"+("latest" if args.is_empty() else args[0])
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
 if "portraits" in args:
  for group in ["warriors","wizards","kings","shooters"]:
   for i in GROUPS[group].size():
    var key=GROUPS[group][i]
    var actor=world.Gait.new()
    world.add_child(actor)
    actor.assemble(world,key,i)
    actor.position=Vector3(-9.,0.,0.)
    actor.rotation.y=-.24
    actor.pose({k=group.left(-1),wait=0.,hit=0.},Vector3.ZERO,.016,null)
    var focus=actor.position+Vector3.UP*1.59
    cam.position=focus+Vector3(0,.08,2.27)
    cam.look_at(focus)
    for frame in 3:
     await process_frame
     RenderingServer.force_draw(false)
    if root.get_texture().get_image().save_png(path+"/"+key+".png")!=OK:
     quit(1)
     return
    actor.queue_free()
  quit()
  return
 if "distance" in args:
  world.formation.start()
  var anchor=Vector3(-9,0,0)
  for i in 4:
   var actor=world.Gait.new()
   world.add_child(actor)
   actor.position=anchor+Vector3((i-1.5)*2.,0.,0.)
   actor.rotation.y=.51
   world.formation.add(world.formation.TROOPS[i]+str(i%2),actor,{hit=0.,wait=0.},Vector3.ZERO,.016)
  world.formation.finish()
  cam.position=anchor+Vector3(0,2.4,10.)
  cam.look_at(anchor+Vector3.UP*1.3)
  for frame in 4:
   await process_frame
   RenderingServer.force_draw(false)
  root.get_texture().get_image().save_png(path+"/distance.png")
  quit()
  return
 var shot=0
 for group in GROUPS:
  if args.size()>1 and "reel" not in args and group not in args: continue
  var row=Node3D.new()
  world.add_child(row)
  row.position=Vector3(-9,0,0)
  var keys=GROUPS[group]
  var mounted=group=="riders"
  for i in keys.size():
   var unit
   if world.kit.has(keys[i]+"-1") or group in ["guardians","household"]:
    unit=world.Gait.new()
    row.add_child(unit)
    var key=keys[i]
    if group=="household" and world.requested==0: key="soldier"+key.right(1)
    unit.assemble(world,key,0)
   else:
    unit=world.mesh_node(world.kit[keys[i]],Vector3.ZERO,row)
   if group in ["warriors","wizards"]: unit.scale=world.fighter_size(i)
   if group in ["kings","shooters"]: unit.scale=world.fighter_size(i)
   if group=="household": unit.scale=[Vector3.ONE,Vector3(.95,1.1,.95),Vector3(1.09,.87,1.09)][i]
   if group=="guardians": unit.scale=Vector3.ONE*[1.,.37,.51,1.][i]
   unit.position.x=(i-(keys.size()-1)*.5)*(2.44 if mounted else 1.53)
   if group=="household": unit.position.x*=1.28
   if group=="guardians": unit.position.x*=1.26
   unit.rotation.y=.93 if mounted else (-.06 if i==0 else -.26)
   if i==0 and group in ["guardians","warriors","wizards","army"]: unit.position.x+=.19
  var center=row.position+Vector3.UP*(1.24 if mounted else 1.14)
  cam.position=center+Vector3(0,.32,6.38 if mounted else (8.18 if group=="guardians" else (7.16 if keys.size()==4 else 5.33)))
  if group=="household": cam.position=center+Vector3(.13,.27,7.55)
  cam.look_at(center)
  if "reel" in args:
   await film(row,keys,cam,center,path,shot)
   shot+=1
   row.queue_free()
   continue
  for frame in 4:
   await process_frame
   RenderingServer.force_draw(false)
  if root.get_texture().get_image().save_png(path+"/"+group+".png")!=OK:
   quit(1)
   return
  row.queue_free()
 quit()


func film(row,keys,cam,center,path,shot):
 var start=cam.position
 var units=[]
 for key in keys:
  var role=key.left(-1)
  if role in ["archon","geomancer","stormbinder"]: role="wizard"
  if role in ["sun_knight","stonewarden","reaver"]: role="warrior"
  units.append({k=role,hit=0.,wait=0.,duck=0.})
 var dt=1./30.
 for frame in 105:
  var t=frame/104.
  var distance=dt*2.86*smoothstep(.04,.17,t)*(1.-smoothstep(.43,.57,t))
  row.position.z+=distance
  for i in units.size():
   var unit=units[i]
   if frame==59+i*5 and unit.k!="villager": unit.wait=.78
   if unit.k=="shooter": unit.duck=.66*sin(t*PI)
   var actor=row.get_child(i)
   actor.rotation.y=lerpf(actor.rotation.y,.06 if unit.k!="scout" and unit.k!="cavalry" else .76,.047)
   actor.pose(unit,Vector3.BACK*distance,dt,null)
  var focus=center+Vector3.BACK*row.position.z
  var direction=(start-center).rotated(Vector3.UP,.28-.56*t)
  cam.position=focus+direction*(1.02-.09*sin(PI*t))
  cam.look_at(focus)
  await process_frame
  RenderingServer.force_draw(false)
  var file=path+"/%04d.jpg"%(shot*105+frame)
  if root.get_texture().get_image().save_jpg(file,.95)!=OK:
   quit(1)
   return
