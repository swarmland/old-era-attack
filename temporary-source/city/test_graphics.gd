extends SceneTree
var failures=0

func check(ok,what):
 if ok: print("PASS ",what)
 else:
  failures+=1
  push_error(what)

func _initialize(): run.call_deferred()

func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.pick=3
 g.start("solo",false)
 var world=g.world
 var m=g.sim
 var p=Vector2.ZERO
 var ally=m.spawn("soldier",0,p)
 var foe=m.spawn("archer",1,p+Vector2.RIGHT)
 g.zoom=45
 g.focus=p
 g.camera(.016)
 m.windup(m.u[6],p,4.,55.,1.)
 var state=hash([m.u,m.banks,m.strikes,m.clock])
 for level in [3,0,1,2,3]:
  g.set_graphics(level)
  for i in 128:
   m.fx(p,p,Color.ORANGE,4.)
   m.fx(p-Vector2.RIGHT*6,p,Color.CYAN)
  world.render(m,g.me,.016)
  var fx=world.impacts
  check(fx.cloud.visible_instance_count==fx.BURSTS[level] and fx.lines.visible_instance_count==fx.TRAILS[level],"Bounded storm on "+g.GRAPHICS[level])
  check(world.fields[0].visible and world.veil.visible,"Telegraph and fog remain active")
  check(world.models[ally.id].get_meta("instanced",false) and world.models[foe.id].get_meta("instanced",false),"Army batches both visible factions")
  check(world.meadow.get_shader_parameter("turf_diff").get_width()==(256 if level==0 else 1024),"Surface resolution matches tier")
  check(world.water_sites.size()==8 and world.daylight.mesh.material.get_shader_parameter("terrain_rays")== (level==3),"Eight springs and tier-specific ray settings")
  check(hash([m.u,m.banks,m.strikes,m.clock])==state,"Graphics leave simulation unchanged")
  world.render(m,g.me,1.)
  check(fx.cloud.visible_instance_count==0 and fx.lines.visible_instance_count==0,"Burst slots expire")
 for i in 25: world.adapt(.035)
 check(world.reduced and world.detail==1 and g.graphics==3,"Sustained slow frames shed detail")
 for i in 60: world.adapt(.016)
 check(world.reduced,"Brief recovery does not cause flicker")
 for i in 210: world.adapt(.016)
 check(not world.reduced and world.detail==3,"Sustained recovery restores the requested tier")
 foe.p=Vector2(67,40)
 world.render(m,g.me,.016)
 check(not world.models[foe.id].visible and not world.models[foe.id].get_meta("instanced",false),"Fog removes stale batches")
 g.zoom=21
 g.camera(.016)
 world.render(m,g.me,.016)
 check(world.models[ally.id].visible and not world.models[ally.id].get_meta("instanced",false),"Zoom restores articulated troops")
 g.queue_free()
 await process_frame
 quit(failures)
