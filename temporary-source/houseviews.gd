extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var world=preload("res://world.gd").new()
 root.add_child(world)
 world.view_model.visible=false
 world.veil.visible=false
 var cam=world.cam
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 cam.fov=30
 var center=Vector3(-9,1.14,0)
 cam.position=center+Vector3(.13,.27,7.55)
 cam.look_at(center)
 for level in [3,0]:
  world.quality(level)
  var actors=[]
  for i in 3:
   var a=world.Gait.new()
   world.add_child(a)
   var key=world.Gait.Champion.HOUSEHOLD[i] if level else "soldier"
   a.assemble(world,key+str(i%2),i)
   a.position=Vector3(-9+(i-1)*1.96,0,0)
   a.scale=[Vector3.ONE,Vector3(.95,1.1,.95),Vector3(1.09,.87,1.09)][i]
   actors.append(a)
  for view in ["front","side","back"]:
   for i in 3:
    var a=actors[i]
    a.rotation.y={"front":(-.06 if i==0 else -.26),"side":1.57,"back":PI-.29}[view]
   for j in 4:
    await process_frame
    RenderingServer.force_draw(false)
   root.get_texture().get_image().save_png("res://.tmp/house-"+str(level)+view+".png")
   if not level: break
  for a in actors: a.queue_free()
 quit()
