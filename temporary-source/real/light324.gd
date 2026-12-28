extends SceneTree
func _initialize():
 for n in [321,322,323,324]:
  var im=Image.load_from_file("res://.tmp/real/pass%d/orders.png"%n)
  assert(im and im.get_width()==1152)
  var values=[]
  var hot=0
  for y in range(233,350):
   for x in range(590,675):
    var color=im.get_pixel(x,y)
    values.append(color.get_luminance())
    if color.r>.86 and color.g>.52 and color.b<.54: hot+=1
  values.sort()
  var lo=values[int(values.size()*.1)]
  var hi=values[int(values.size()*.9)]
  print("LIGHT ",n," area ",values.size()," p10 ",lo," p90 ",hi," span ",hi-lo," warm ",hot)
 quit()
