extends SceneTree

# Compare the same four-hatchling encounter on both presets. Exclude
# startup and 30 warm-up frames, then report wall-clock ms per frame.
func _initialize(): run.call_deferred()
func run():
 seed(201)
 DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
 RenderingServer.render_loop_enabled=false
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=1
 g.start("solo",false)
 var m=g.sim
 m.clock=m.Dragon.WAKE
 m.Dragon.update(m)
 m.Dragon.provoke(m)
 m.Dragon.hatch(m,2)
 var boss=m.u[m.raid.id]
 m.u[1].p=m.Dragon.DEN+Vector2.DOWN*11.
 g.world.showcase(-1,0,0.,1)
 g.hud.visible=false
 for level in [3,0]:
  g.set_graphics(level)
  var samples=[]
  var total=0
  for i in 150:
   var start=Time.get_ticks_usec()
   m.clock=m.Dragon.WAKE+i/30.
   boss.wait=1.8-fmod(i/30.,1.8)
   if i%6==0:
    var dest=m.Dragon.DEN+Vector2(0,2.5+3.7*(i/6%4))
    m.fx(m.Dragon.DEN,dest,m.Dragon.FIRE)
    m.fx(dest,dest,m.Dragon.FIRE,2.24)
   g.pitch=.061
   g.yaw=.13*sin(i*.04)
   g.camera(1./30.)
   g.world.render(m,g.me,1./30.)
   await process_frame
   RenderingServer.force_draw(true,1./30.)
   if i>=30:
    var us=Time.get_ticks_usec()-start
    samples.append(us)
    total+=us
  samples.sort()
  var count=samples.size()
  print("BENCH ",level," brood ",m.raid.brood.size()," mean ms ",total/(1000.*count)," p95 ms ",samples[ceili(count*.95)-1]/1000.)
 g.queue_free()
 await process_frame
 quit()
