extends SceneTree
var g
func _initialize(): run.call_deferred()
func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.pick=1
 g.start("solo",false)
 g.address.hide()
 g.yaw=0.
 g.pitch=-.15
 var m=g.sim
 var a=m.u[1]
 var b=m.u[5]
 var c=m.u[4]
 var ally=m.u[2]
 var p=Vector2(-394.,237.)
 for unit in m.u.values():
  if unit.id not in [1,2,4,5] and unit.p.distance_to(p)<9. and not m.solid(unit):
   unit.p+=Vector2(-20,10)
 a.p=p
 b.p=p+Vector2(0,-5.)
 c.p=p+Vector2(-2.1,-4.8)
 ally.p=p+Vector2(2.1,-4.8)
 for unit in [a,b,c,ally]:
  unit.face=0.
  unit.shield=0.
 g.hud.compact=true
 var dt=1./30.
 var full="full" in OS.get_cmdline_user_args()
 for i in range(-5,171):
  m.clock=10.+i*dt
  g.elapsed=m.clock
  for unit in [a,b,c,ally]:
   unit.hit=maxf(0.,unit.hit-dt)
   if unit.respawn>0: unit.respawn-=dt
  if i in [10,28,48]:
   var prev=b.hp
   a.shot_at=m.clock
   a.ammo[a.weapon]-=1
   m.hurt(a,b,9999. if i==48 else 175.)
   m.Shooter.impact(m,a,b,prev,i!=10)
  if i==21 or i==91: m.hurt(c,a,310.)
  if i==58: m.hurt(a,c,9999.)
  if i==69: m.hurt(c,ally,9999.)
  if i==110: m.hurt(c,a,9999.)
  g.camera(dt)
  g.world.render(m,1,dt)
  g.hud.queue_redraw()
  if full or i in [-1,11,23,50,60,68,76,82,91,99,114,125,134,151]:
   await process_frame
   await RenderingServer.frame_post_draw
   if i>=0:
    var img=root.get_texture().get_image()
    img.save_jpg("res://.tmp/damage/frames/%03d.jpg"%i,.96)
    if i%10==0 or not full: print(i," active ",g.world.departures.size()," ally ",g.world.models[2].position)
 quit()
