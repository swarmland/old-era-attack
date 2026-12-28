extends SceneTree
const Stream=preload("res://state_stream.gd")
const TeamView=preload("res://team_view.gd")
const Snapshot=preload("res://snapshot.gd")
const Match=preload("res://match.gd")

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

func battle(m,extra:int):
 for i in extra:
  var point=Vector2(6+i%10,(i/10)-6)*(1-2*(i%2))
  m.spawn("soldier",i%2,point)

# Compare the same changing payloads. Excludes per-team orders and transport overhead.
func network_sample(extra:int) -> bool:
 var host=Match.new()
 var clients=[Match.new(),Match.new()]
 var projector=TeamView.new()
 battle(host,extra)
 var streams=[Stream.new(),Stream.new()]
 var baseline=0
 var current=0
 var times=[]
 var old_times=[]
 var projection_times=[]
 for i in 60:
  host.tick(.05)
  host.tick(.05)
  var projection=0
  var encoded=0
  var full=0
  for side in 2:
   var stream=streams[side]
   var last=stream.tick
   var client=clients[side]
   var start=Time.get_ticks_usec()
   var view=projector.build(host,side,host.effects)
   projection+=Time.get_ticks_usec()-start
   start=Time.get_ticks_usec()
   var data=Snapshot.encode(view,view.effects)
   baseline+=data.compress(Snapshot.COMPRESSION).size()
   full+=Time.get_ticks_usec()-start
   start=Time.get_ticks_usec()
   stream.advance(view,view.effects,2*i+2)
   var packet=stream.frame(view,view.effects,last)
   encoded+=Time.get_ticks_usec()-start
   current+=packet[1].size()
   if not Stream.install(client,side*4,last,packet,host.rallies[side]):
    push_error("Snapshot install failed at tick %d"%(2*i+2))
    return false
   # Reappearing units can have a different dictionary insertion order.
   if client.u!=view.u or Snapshot.encode(client,client.effects,view.u)!=data:
    push_error("Snapshot round trip failed at tick %d"%(2*i+2))
    return false
   client.effects.clear()
  projection_times.append(projection)
  times.append(encoded)
  old_times.append(full)
  host.effects.clear()
 print("Extra units %d, mean bytes per team snapshot %d -> %d (%.1f%% smaller)"%[extra,baseline/120,current/120,100.*(baseline-current)/baseline])
 stats("Both views",projection_times)
 stats("Both full encodes",old_times)
 stats("Both stream encodes",times)
 return true

func run():
 if "network" in OS.get_cmdline_user_args():
  quit(0 if network_sample(0) and network_sample(260) else 1)
  return
 if DisplayServer.get_name()=="headless":
  for scenario in ["Opening","Army","Battle (+260)"]:
   var m=Match.new()
   if scenario=="Army": populate(m)
   elif scenario=="Battle (+260)": battle(m,260)
   var samples=[]
   for step in 300:
    var start=Time.get_ticks_usec()
    m.tick(.05)
    samples.append(Time.get_ticks_usec()-start)
    m.effects.clear()
   stats(scenario+" tick",samples)
   print("State ",hash([m.u,m.banks,m.shrine,m.strikes]))
  quit()
  return
 DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
 var start=Time.get_ticks_usec()
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 print("Preset ",g.GRAPHICS[g.graphics])
 print("Scene setup ms ",(Time.get_ticks_usec()-start)/1000.)
 var args=OS.get_cmdline_user_args()
 # Explicit presentation keeps covered benchmark windows from skipping draws.
 var explicit="capture" in args
 if explicit: RenderingServer.render_loop_enabled=false
 for mode in ["full","nohud","noshadow","nomulti","noextras","nopost","nofx","full"]:
  var role=3
  print("MODE ",mode)
  if g.me>=0: g.reset()
  g.pick=role
  g.start("solo",false)
  Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
  if role==3:
   populate(g.sim)
   g.zoom=45
   g.focus=Vector2.ZERO
  else:
   g.sim.u[role].p=Vector2(-6.,.5)
   g.pitch=-.32
  g.hud.visible=mode!="nohud"
  g.world.sun.shadow_enabled=mode!="noshadow"
  g.world.extras.visible=mode!="noextras"
  g.world.daylight.visible=mode!="nopost"
  root.msaa_3d=Viewport.MSAA_DISABLED if mode=="nomulti" else g.original_msaa
  var frames=[]
  var cpu=[]
  var calls=[]
  var triangles=[]
  for i in 66:
   start=Time.get_ticks_usec()
   if "pan" in args:
    if role==3: g.focus.x=7.*sin(i*.028)
    else: g.yaw=-PI*.5+.33*sin(i*.028)
   if mode!="nofx" and role==3 and "storm" in args and i%8==0:
    for j in 24:
     var pt=Vector2.from_angle(j*2.4+i*.21)*(2.+j%11)
     g.sim.fx(pt,pt,Color.ORANGE if j%2 else Color.CYAN,3.+j%4)
     g.sim.fx(-pt,pt,Color.GOLD)
   g._process(1./60.)
   var processing=Time.get_ticks_usec()-start
   if explicit:
    await process_frame
    RenderingServer.force_draw(true,1./60.)
   else: await RenderingServer.frame_post_draw
   if i<12: continue
   frames.append(Time.get_ticks_usec()-start)
   cpu.append(processing)
   calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
   triangles.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
  stats("Wizard frame" if role==2 else "Army frame",frames)
  stats("Main update",cpu)
  if false:
   DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.tmp/bench"))
   root.get_texture().get_image().save_png("res://.tmp/bench/%s-%d.png"%[g.GRAPHICS[g.graphics],role])
  calls.sort()
  triangles.sort()
  print("Median draws ",calls[27]," primitives ",triangles[27])
 g.queue_free()
 await process_frame
 quit()
