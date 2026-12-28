extends SceneTree
const Match=preload("res://.tmp/reuse/original/match.gd")

func _initialize():
 run.call_deferred()

func stats(label,samples):
 var total=0.
 for sample in samples: total+=sample
 samples.sort()
 print("%s mean %.3f ms, p95 %.3f ms"%[label,total/samples.size()/1000.,samples[ceili(.95*samples.size())-1]/1000.])

func populate(m):
 for side in 2:
  for i in 32:
   var p=Vector2(7+i%4*1.5,(i/4-4)*1.5)
   m.spawn(["soldier","archer","cavalry","scout"][i%4],side,p*(1-2*side))

func run():
 if DisplayServer.get_name()=="headless":
  for dense in [false,true]:
   var m=Match.new()
   if dense: populate(m)
   var samples=[]
   for step in 300:
    var start=Time.get_ticks_usec()
    m.tick(.05)
    samples.append(Time.get_ticks_usec()-start)
    m.effects.clear()
   stats("Army tick" if dense else "Opening tick",samples)
   print("State ",hash([m.u,m.banks,m.shrine,m.strikes]))
  quit()
  return
 DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
 var start=Time.get_ticks_usec()
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 print("Preset ",g.GRAPHICS[g.graphics])
 print("Scene setup ms ",(Time.get_ticks_usec()-start)/1000.)
 for role in [2,3]:
  if g.me>=0: g.reset()
  g.pick=role
  g.start("solo",false)
  if role==3:
   populate(g.sim)
   g.zoom=45
   g.focus=Vector2.ZERO
  else:
   g.sim.u[role].p=Vector2(-6.,.5)
   g.pitch=-.32
  var frames=[]
  var calls=[]
  var triangles=[]
  for i in 150:
   start=Time.get_ticks_usec()
   if role==3 and "storm" in OS.get_cmdline_user_args() and i%8==0:
    for j in 24:
     var pt=Vector2.from_angle(j*2.4+i*.21)*(2.+j%11)
     g.sim.fx(pt,pt,Color.ORANGE if j%2 else Color.CYAN,3.+j%4)
     g.sim.fx(-pt,pt,Color.GOLD)
   g._process(1./60.)
   await RenderingServer.frame_post_draw
   if i<30: continue
   frames.append(Time.get_ticks_usec()-start)
   calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
   triangles.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
  stats("Wizard frame" if role==2 else "Army frame",frames)
  calls.sort()
  triangles.sort()
  print("Median draws ",calls[60]," primitives ",triangles[60])
 g.queue_free()
 await process_frame
 quit()
