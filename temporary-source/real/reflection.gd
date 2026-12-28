extends SceneTree
func _initialize():
 var im=Image.load_from_file("res://.tmp/real/brookProbe332/firstbend.png")
 for y in range(358,411,5):
  var row=[]
  for x in [762,785,809,825,840,857]:
   var c=im.get_pixel(x,y)
   row.append(Vector3i(c.r*1152,c.g*720,c.b*255))
  print(y,row)
 quit()
