extends SceneTree
# Matched turntable poses, using the game's own meshes, materials and light.
const GROUPS={
 "warriors":["warrior0","sun_knight0","stonewarden0","reaver0"],
 "wizards":["wizard0","archon0","geomancer0","stormbinder0"],
 "kings":["king0","king2","king4"],
 "shooters":["shooter0","shooter2","shooter4"],
 "army":["villager1","soldier1","archer1","guard2"],
 "riders":["cavalry1","scout1"],
 "guardians":["warden2","treant2","golem2","tidecaller2"]
}

func _initialize(): capture.call_deferred()

func capture():
 var world=preload("res://world.gd").new()
 root.add_child(world)
 world.view_model.visible=false
 world.veil.visible=false
 var cam=world.cam
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 cam.fov=30
 var args=OS.get_cmdline_user_args()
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
    var focus=actor.position+Vector3.UP*1.49
    cam.position=focus+Vector3(0,.08,1.98)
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
 for group in GROUPS:
  if args.size()>1 and group not in args: continue
  var row=Node3D.new()
  world.add_child(row)
  row.position=Vector3(-9,0,0)
  var keys=GROUPS[group]
  var mounted=group=="riders"
  for i in keys.size():
   var unit
   if world.kit.has(keys[i]+"-1"):
    unit=world.Gait.new()
    row.add_child(unit)
    unit.assemble(world,keys[i],0)
   else:
    unit=world.mesh_node(world.kit[keys[i]],Vector3.ZERO,row)
   if group=="guardians": unit.scale=Vector3.ONE*[1.,.37,.51,1.][i]
   unit.position.x=(i-(keys.size()-1)*.5)*(2.44 if mounted else .99)
   if group=="guardians": unit.position.x*=1.26
   unit.rotation.y=.93 if mounted else -.31
  var center=row.position+Vector3.UP*(1.24 if mounted else 1.03)
  cam.position=center+Vector3(0,.32,6.38 if mounted else (5.83 if group=="guardians" else 4.54))
  cam.look_at(center)
  for frame in 4:
   await process_frame
   RenderingServer.force_draw(false)
  if root.get_texture().get_image().save_png(path+"/"+group+".png")!=OK:
   quit(1)
   return
  row.queue_free()
 quit()
