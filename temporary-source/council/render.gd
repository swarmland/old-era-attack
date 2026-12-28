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
  g._process(.033)
  g.hud.queue_redraw()
  await process_frame
  RenderingServer.force_draw(false)
 root.get_texture().get_image().save_png("res://.tmp/council/"+key+".png")
func hover(at):
 g.hud.atlas.target=at
func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=3
 await shoot("menu",Vector2.ZERO)
 g.queue_free()
 await process_frame
 quit()
