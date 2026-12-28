extends SceneTree
const GROUPS={
 "Warriors":["warrior0","sun_knight0","stonewarden0","reaver0"],
 "Wizards":["wizard0","archon0","geomancer0","stormbinder0"],
 "Kings":["king0","king2","king4"],
 "Shooters":["shooter0","shooter2","shooter4"]
}
const DT=1./30.
func _initialize(): run.call_deferred()
func run():
 var world=preload("res://world.gd").new()
 root.add_child(world)
 world.view_model.visible=false
 world.veil.visible=false
 var cam=world.cam
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 cam.fov=30.
 RenderingServer.render_loop_enabled=false
 for group in GROUPS:
  var role=group.to_lower().trim_suffix("s")
  var keys=GROUPS[group]
  var rigs=[]
  var row=Node3D.new()
  world.add_child(row)
  row.position=Vector3(-9,0,-1.)
  for i in keys.size():
   var rig=world.Gait.new()
   row.add_child(rig)
   rig.assemble(world,keys[i],i)
   rig.position.x=(i-(keys.size()-1)*.5)*1.22
   rig.scale=world.fighter_size(i) if group in ["Warriors","Wizards"] else [Vector3.ONE,Vector3(.95,1.1,.95),Vector3(1.09,.87,1.09)][i]
   rigs.append(rig)
  var state={k=role,wait=0.,hit=0.,cd=[0.,0.,0.,0.],lift=0.,duck=0.}
  for frame in 135:
   var t=frame*DT
   var step=Vector3.BACK*2.25*DT*smoothstep(.5,.94,t)*(1.-smoothstep(2.,2.45,t))
   row.position+=step
   state.wait=maxf(0.,state.wait-DT)
   if frame==86: state.wait=.88
   if role=="shooter":
    state.duck=smoothstep(2.37,2.72,t)-smoothstep(3.14,3.53,t)
   for i in rigs.size():
    rigs[i].pose(state,step,DT,null)
   var angle=.38*cos(t*.89)
   var center=row.position+Vector3.UP*1.04
   var radius=6.14 if rigs.size()==4 else 4.96
   cam.position=center+Vector3(sin(angle),.065,cos(angle))*radius
   cam.look_at(center)
   await process_frame
   RenderingServer.force_draw(false,DT)
  row.queue_free()
 print("COMPLETE")
 quit()
