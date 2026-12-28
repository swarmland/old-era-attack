extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.pick=2
 g.start("solo",false)
 var m=g.sim
 var cam=g.world.cam
 var samples=0
 var missed=0
 for team in [0,1]:
  for side in [-1.,1.]:
   for distance in [10.35,18.,34.]:
    g.hero_distance=distance
    g.hero_zoom=distance
    var low=INF
    var worst=0.
    for i in 241:
     var gap=12.-i/24.
     var p=m.Fort.point(team,83.,side*m.Fort.WIDTH-gap)
     m.u[g.me].p=p
     var before=cam.rotation.x
     g.camera(1./60.)
     if i<30: continue
     var foot=g.world.pos(p)
     var ray=cam.position-foot
     if ray.z>gap-.85:
      low=minf(low,ray.y*(gap-.85)/ray.z)
     if not cam.is_position_in_frustum(foot): missed+=1
     worst=maxf(worst,absf(rad_to_deg(before-cam.rotation.x)))
     samples+=1
    print("WALL ",team," ",side," zoom ",distance," min height ",low," max pitch step ",worst)
 print("SAMPLES ",samples," missed ",missed)
 g.queue_free()
 await process_frame
 quit()
