extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.pick=2
 g.start("solo",false)
 var m=g.sim
 var w=g.world
 var pool=m.u.values().filter(func(a):return a.k=="water" and a.p.distance_to(Vector2(-144.,42.))<1.)[0]
 m.u[2].p=pool.p+Vector2(-2.,2.)
 g.camera(.016)
 w.render(m,g.me,.016)
 var n=w.models[pool.id]
 print("POOL ",pool.p," ",n.transform)
 var heights={}
 for i in n.mesh.get_surface_count():
  var s=n.mesh.surface_get_arrays(i)
  for j in s[Mesh.ARRAY_VERTEX].size():
   if s[Mesh.ARRAY_COLOR][j].a<.107 or s[Mesh.ARRAY_COLOR][j].a>.125:continue
   var v=n.transform*s[Mesh.ARRAY_VERTEX][j]
   heights[v.y]=maxf(heights.get(v.y,0.),pool.p.distance_to(Vector2(v.x,v.z)))
 print("WATER SURFACE ",heights)
 var foam=w.extras.get_node("FordFoam").mesh
 print("Ford foam surfaces ",foam.get_surface_count()," vertices ",foam.surface_get_array_len(0)," triangles ",foam.surface_get_array_index_len(0)/3)
 g.queue_free()
 await process_frame
 quit()
