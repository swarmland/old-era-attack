extends SceneTree
func _initialize():
 for build in [328,330,331,332,333,334]:
  var shot=Image.load_from_file("res://.tmp/real/brook%d/heroford.png"%build)
  for box in [Rect2i(504,438,42,20),Rect2i(826,448,34,17)]:
   var bright=0
   var peak=0.
   for y in range(box.position.y,box.end.y):
    for x in range(box.position.x,box.end.x):
     var value=shot.get_pixel(x,y).get_luminance()
     peak=maxf(peak,value)
     if value>.85: bright+=1
   print("FORD ",build," ",box.position," bright ",bright," peak ",peak)
 quit()
