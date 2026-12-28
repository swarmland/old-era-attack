extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.pick=3
 g.start("solo",false)
 var camera=g.world.cam
 var summit=Vector2(32.,-3.)
 g.world.arcana.crowns=[{summit={p=summit}}]
 var drifts=[]
 var worst=[]
 for zoom in [21.]:
  for angle in [0]:
   var start=summit+Vector2.from_angle(angle*TAU/8.)*4.3
   for direction in [5]:
    var tile=start+Vector2.from_angle(direction*TAU/6.)*5.
    for button in [4]:
     g.focus=start
     g.zoom=zoom
     for frame in 75: g.camera(1./60.)
     var pixel=camera.unproject_position(g.world.pos(tile))
     var ground=g.world.point(pixel)
     g.lens.scroll_map(g.zoom,button,(ground-start)/zoom)
     var drift=0.
     for frame in 75:
      g.camera(1./60.)
      drift=maxf(drift,pixel.distance_to(camera.unproject_position(g.world.pos(tile))))
      if frame%4==0: print(frame," ",pixel.distance_to(camera.unproject_position(g.world.pos(tile)))," ",g.lens.pending_zoom," ",g.focus," angle ",g.lens.map_pitch)
     if worst.is_empty() or drift>worst[0]: worst=[drift,zoom,angle,direction,button]
     drifts.append(drift)
 drifts.sort()
 print("ZOOM samples ",drifts.size()," median ",0," p95 ",0," worst [px, zoom, bank, direction, button] ",worst)
 g.queue_free()
 await process_frame
 quit()
