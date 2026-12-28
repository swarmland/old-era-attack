extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 var errors=0
 for role in [1,0,3]:
  if g.me>=0: g.reset()
  g.pick=role
  g.start("solo",false)
  var m=g.sim
  var p=Vector2(33.,-2.)
  m.u[g.me].p=p+Vector2(-6.,.45)
  m.u[g.me].goal=m.u[g.me].p
  g.focus=p
  g.zoom=26.
  g.yaw=-PI*.5 if role==1 else 0.
  g.pitch=.086 if role==1 else -.1
  var a=m.spawn("cavalry",0,p)
  var b=m.spawn("cavalry",0,p+Vector2(0.,-3.5))
  m.crowns[0].summit={p=p+Vector2(.2,-5.),ends=30.}
  var bearings=[]
  for offset in [3.5,1.87,3.5]:
   b.p=p-Vector2(0.,offset)
   b.goal=b.p
   var peak=0.
   var pace=0.
   var last=null
   for j in 38:
    g.camera(.016)
    g.world.render(m,g.me,.016)
    var actor=g.world.models[a.id]
    if last!=null: peak=maxf(peak,absf(angle_difference(last,actor.rotation.y)))
    last=actor.rotation.y
    pace=maxf(pace,actor.pace)
    m.clock+=.016
   bearings.append(last)
   print("RANK ",role," gap ",offset," yaw ",last," max frame turn ",peak," peak pace ",pace)
   if peak>.07361 or pace>.001 or a.p!=p: errors+=1
  if absf(angle_difference(bearings[0],bearings[1]))<.1 or absf(angle_difference(bearings[0],bearings[2]))>.002: errors+=1
 print("ERROR COUNT ",errors)
 g.queue_free()
 await process_frame
 quit(errors)
