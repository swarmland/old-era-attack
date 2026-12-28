extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var world=Node3D.new()
 root.add_child(world)
 var fx=preload("res://impacts.gd").new()
 fx.prints_mesh=fx.batch(world,fx.cards(2,preload("res://footprints.gdshader"),null),fx.PRINT_LIMIT.back())
 for i in fx.PRINT_LIMIT.back(): fx.footfall(Vector3(i,0.,3.),.1,true,3)
 var samples=[]
 for j in 21:
  var start=Time.get_ticks_usec()
  for frame in 240:
   if frame%3==0: fx.footfall(Vector3(frame,0.,3.),.3,true,3)
   fx.update_prints(fx.PRINT_LIMIT[3],.01667)
  samples.append(float(Time.get_ticks_usec()-start)/240.)
 samples.sort()
 print("us per frame median ",samples[10]," p95 ",samples[19]," count ",fx.prints_mesh.visible_instance_count)
 world.free()
 quit()
