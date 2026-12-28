extends SceneTree
class ReviewMap extends "res://tactical_map.gd":
 var target=Vector2.ZERO
 func draw():
  hud.pointer=project(target)
  super.draw()
var g
func _initialize(): run.call_deferred()
func shoot(key,p):
 g.focus=p
 for i in 7:
  if key=="landing": hover(g.sim.Fort.point(1,88.,-41.))
  if key=="atlas": hover(Vector2(320,250))
  if key=="route": hover(Vector2(-499,-324))
  g.camera(.033)
  g.world.render(g.sim,3,.033)
  g.hud.queue_redraw()
  await process_frame
  RenderingServer.force_draw(false)
 root.get_texture().get_image().save_png("res://.tmp/straits/"+key+".png")
func hover(at):
 g.hud.atlas.target=at
func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=3
 g.start("solo",false)
 g.address.visible=false
 g.set_graphics(3)
 g.graphics_notice=0.
 var m=g.sim
 g.hud.atlas=ReviewMap.new(g.hud)
 var map=g.hud.atlas
 map.game=g
 var p=m.u[3].p
 g.zoom=46.
 g.hud.visible=true
 map.expanded=true
 map.layout()
 hover(Vector2(310,126))
 await shoot("atlas",p)
 await shoot("route",p)
 m.crowns[0].fort.age=2
 m.banks[0]=[999,999,999,999]
 m.spawn("academy",0,m.Fort.point(0,86.,14.))
 for order in [m.Cmd.SHIPBUILDING,m.Cmd.TRANSPORT,m.Cmd.WARSHIP]:
  m.command(3,order,p)
 var ship=m.navy.fleet(m,0)[0]
 m.spawn("siege",0,ship.p+Vector2.LEFT*7)
 m.command(3,m.Cmd.BOARD,p)
 g.placement=m.Cmd.SAIL
 hover(m.Fort.point(1,88.,-41.))
 await shoot("landing",p)
 print("PASSAGE ",map.passage.size()," ",map.sailing_metres," to ",map.unproject(g.hud.pointer))
 g.placement=-1
 map.expanded=false
 await shoot("port",ship.p)
 g.hud.visible=false
 g.zoom=82.
 await shoot("bridge",Vector2(-360,236))
 g.queue_free()
 await process_frame
 quit()
