extends SceneTree
class TimedFormation extends "res://formation.gd":
 var micros=0
 var calls=0
 func boot_contacts(actor,terrain):
  var t=Time.get_ticks_usec()
  var result=super.boot_contacts(actor,terrain)
  micros+=Time.get_ticks_usec()-t
  calls+=1
  return result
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
 print("%s mean %.3f ms, p95 %.3f ms, p99 %.3f ms"%[label,total/samples.size()/1000.,samples[ceili(.95*samples.size())-1]/1000.,samples[ceili(.99*samples.size())-1]/1000.])

func populate(m):
 for side in 2:
  for i in 32:
   var p=Vector2(7+i%4*1.5,(i/4-4)*1.5)
   m.spawn(["soldier","archer","cavalry","scout"][i%4],side,p*(1-2*side))

# Crowded river crossing, both rosters present. Count starting workers and garrisons.
func muster(m):
 const Residents=preload("res://population.gd")
 for side in 2:
  var sign_x=1-2*side
  for slot in 4:
   var hero=m.u[side*4+slot]
   hero.p=Vector2(sign_x*(4+slot),-slot)
   hero.goal=hero.p
  for i in (Residents.LIMIT-Residents.census(m,side)):
   var p=Vector2(sign_x*(3.5+i%9*1.55),(i/9-4)*1.7)
   m.spawn(["soldier","archer","cavalry","scout","siege"][i%5],side,p)
  assert(Residents.census(m,side)==Residents.LIMIT)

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

# Exercise missed sends and recovery across a full match without opening sockets.
func network_match(draft=0,handoffs=false,swapped=false) -> bool:
 var host=Match.new()
 if draft<0 or draft>=host.Bots.LINEUPS.size():
  push_error("Unknown bot draft")
  return false
 host.Bots.draft(host,draft,swapped)
 var first_side=int(swapped)
 var seats=[0,4]
 var joined=0
 var projector=TeamView.new()
 var clients=[Match.new(),Match.new()]
 var streams=[Stream.new(),Stream.new()]
 var last=[-1,-1]
 var skipped=0
 var received=0
 var tick=0
 while host.winner<0 and tick<20*4500:
  # Alternate controllers without pausing the other team. Rejoining loses
  # the local baseline, even when the server still has a valid delta.
  if handoffs and tick%600==0:
   var side=(joined+first_side)%2
   var role=(joined/2)%4
   var slot=host.Roster.slot(side,role)
   var choice=(draft+joined/2+1)%host.Loadouts.count(role)
   if not host.Loadouts.take_seat(host,slot,choice):
    push_error("Seat %d rejected at tick %d"%[slot,tick])
    return false
   seats[side]=slot
   clients[side]=Match.new()
   last[side]=-1
   joined+=1
  if handoffs and tick%600==60:
   host.Bots.handoff(host,seats[(joined+first_side-1)%2],false)
  for step in 2:
   host.tick(.05)
   tick+=1
   if host.winner>=0: break
  for side in 2:
   var view=projector.build(host,side,host.effects)
   var stream=streams[side]
   var client=clients[side]
   stream.advance(view,view.effects,tick)
   # Drop three consecutive sends at different times for each team.
   if host.winner<0 and (tick/2+11*side)%97<3:
    skipped+=1
    continue
   var packet=stream.frame(view,view.effects,last[side])
   if not Stream.install(client,seats[side],last[side],packet,host.rallies[side].duplicate(true)):
    push_error("Team %d rejected frame at tick %d"%[side,tick])
    return false
   for field in Snapshot.FIELDS:
    if client.get(field)!=view[field]:
     push_error("Team %d drift in %s at tick %d"%[side,field,tick])
     return false
   client.effects.clear()
   last[side]=tick
   received+=1
  host.effects.clear()
  if tick%6000==0: print("Verified through %d seconds"%roundi(host.clock))
 if handoffs: print("Takeovers ",joined)
 print("Winner %d at tick %d, verified %d frames, skipped %d"%[host.winner,tick,received,skipped])
 return host.winner>=0

func run():
 if "endurance" in OS.get_cmdline_user_args():
  var options=OS.get_cmdline_user_args()
  var draft=0
  for option in options:
   if option.is_valid_int(): draft=int(option)
  quit(0 if network_match(draft,"handoffs" in options,"swap" in options) else 1)
  return
 if "network" in OS.get_cmdline_user_args():
  quit(0 if network_sample(0) and network_sample(260) else 1)
  return
 var headless=DisplayServer.get_name()=="headless"
 var args=OS.get_cmdline_user_args()
 if headless and "updates" not in args:
  for scenario in ["Opening","Army","Battle (+260)"]:
   var m=Match.new()
   if scenario=="Army" and "muster" in OS.get_cmdline_user_args(): muster(m)
   elif scenario=="Army": populate(m)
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
 if not headless: DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
 var start=Time.get_ticks_usec()
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 var sample=TimedFormation.new()
 for info in g.world.formation.get_property_list():
  if info.usage&PROPERTY_USAGE_SCRIPT_VARIABLE:
   sample.set(info.name,g.world.formation.get(info.name))
 g.world.formation=sample
 g.set_process(false)
 g.set_process_unhandled_input(false)
 print("Preset ",g.GRAPHICS[g.graphics])
 print("Scene setup ms ",(Time.get_ticks_usec()-start)/1000.)
 # Explicit presentation keeps covered benchmark windows from skipping draws.
 var explicit="capture" in args or "review" in args
 var warmup=90 if "review" in args else 30
 var count=300 if "review" in args else 120
 if explicit: RenderingServer.render_loop_enabled=false
 for case in [1,2,3,4]:
  var role=mini(case,3)
  if g.me>=0: g.reset()
  g.pick=role
  g.start("solo",false)
  Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
  if role==3:
   if "muster" in args: muster(g.sim)
   else: populate(g.sim)
   g.zoom=45 if case==3 else 26
   g.focus=Vector2.ZERO
  else:
   g.sim.u[role].p=Vector2(-6.,.5)
   g.pitch=-.32
  var boot_time=[]
  var boot_calls=0
  var frames=[]
  var cpu=[]
  var ticks=[]
  var presentation=[]
  var calls=[]
  var triangles=[]
  var switches=0
  for i in (warmup+count):
   sample.micros=0
   sample.calls=0
   start=Time.get_ticks_usec()
   if "pan" in args:
    if role==3: g.focus.x=7.*sin(i*.028)
    else: g.yaw=-PI*.5+.33*sin(i*.028)
   if role==3 and "storm" in args and i%8==0:
    for j in 24:
     var pt=Vector2.from_angle(j*2.4+i*.21)*(2.+j%11)
     g.sim.fx(pt,pt,Color.ORANGE if j%2 else Color.CYAN,3.+j%4)
     g.sim.fx(-pt,pt,Color.GOLD)
   var detail=g.world.detail
   var clock=g.sim.clock
   g._process(1./60.)
   if detail!=g.world.detail: switches+=1
   var processing=Time.get_ticks_usec()-start
   if not headless:
    if explicit:
     await process_frame
     RenderingServer.force_draw(true,1./60.)
    else: await RenderingServer.frame_post_draw
   if i<warmup: continue
   boot_time.append(sample.micros)
   boot_calls+=sample.calls
   cpu.append(processing)
   if clock==g.sim.clock: presentation.append(processing)
   else: ticks.append(processing)
   if headless: continue
   frames.append(Time.get_ticks_usec()-start)
   calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
   triangles.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
  if headless:
   stats("Boots case %d (%d calls)"%[case,boot_calls],boot_time)
   stats(["","First person","Hero","Army"][role]+" CPU update",cpu)
   stats("Update including tick",ticks)
   stats("Update between ticks",presentation)
   print("State ",hash([g.sim.u,g.sim.banks,g.sim.shrine,g.sim.strikes]))
   continue
  stats("Wizard frame" if role==2 else "Army frame",frames)
  stats("Main update",cpu)
  if "review" in args and ticks and presentation:
   stats("Update including tick",ticks)
   stats("Update between ticks",presentation)
  if "capture" in args:
   DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.tmp/bench"))
   root.get_texture().get_image().save_png("res://.tmp/bench/%s-%d.png"%[g.GRAPHICS[g.graphics],role])
  calls.sort()
  triangles.sort()
  print("Median draws ",calls[count/2]," primitives ",triangles[count/2])
  print("Tier ",g.world.detail," switches ",switches," VRAM MB ",Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.)
  if "review" in args: print("State ",hash([g.sim.u,g.sim.banks,g.sim.shrine,g.sim.strikes]))
 # Let the audio mixer release in-flight Ogg playbacks after the last
 # sample. Fixed-fps process frames alone do not advance the audio clock.
 g.sound.muted=true
 for i in 8:
  OS.delay_msec(16)
  await process_frame
 g.queue_free()
 await process_frame
 quit()
