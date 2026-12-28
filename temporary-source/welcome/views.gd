extends SceneTree
var g
func _initialize(): run.call_deferred()
func run():
 RenderingServer.render_loop_enabled=false
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 for r in 4:
  if g.me>=0: g.reset()
  g.pick=r
  g.start("solo",false)
  g.world.showcase(-1,0,0.,0)
  g.hud.visible=false
  g.set_graphics(3)
  var m=g.sim
  var a=m.u[r]
  var p=[Vector2(-389,239),Vector2(-15,0),Vector2(-4,1),Vector2(-407,240)][r]
  a.p=p if r!=3 else a.p
  a.goal=a.p
  a.face=PI*.48
  g.focus=p
  g.zoom=28.
  g.pitch=-.10
  g.yaw=-PI*.5
  g.hero_zoom=10.
  g.hero_distance=10.
  if r==0 or r==2:
   for j in 4:
    var unit=m.spawn("soldier" if j%2 else "archer",1,p+Vector2(2.35+j*.82,-1.7+j*.66))
    unit.face=-PI*.5
   if r==2:
    m.fx(p,p+Vector2(2.35,-1.7),Color("fc8346"))
    m.fx(p+Vector2(2.35,-1.7),p+Vector2(2.35,-1.7),Color("fc8346"),2.3)
   else:
    m.fx(p,p,Color("ffca5a"),2.1)
  for j in 7:
   g.camera(.016)
   g.world.render(m,r,.016)
   await process_frame
   RenderingServer.force_draw(false)
  root.get_texture().get_image().save_png("res://.tmp/welcome/role%d.png"%r)
 g.queue_free()
 await process_frame
 quit()
