extends SceneTree
class Bar:
 extends "res://hud_canvas.gd"
 func _draw():
  for i in 7:
   bar(990.734,512.39+i*11.,65.,5.,pow(.1,i+2),Color.RED)
func _initialize(): go.call_deferred()
func go():
 var b=Bar.new()
 root.add_child(b)
 await process_frame
 await RenderingServer.frame_post_draw
 print("Rendered extreme low-health fractions")
 quit()
