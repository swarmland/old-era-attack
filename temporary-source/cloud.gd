extends SceneTree
func _initialize():
 var im=Image.load_from_file("res://.tmp/clouds.hdr")
 im.generate_mipmaps()
 var peak=0.
 var pos=Vector2.ZERO
 for x in range(0,im.get_width(),4):
  for y in range(0,im.get_height()/2,4):
   var c=im.get_pixel(x,y)
   if c.r+c.g+c.b>peak:
    pos=Vector2(x,y)/Vector2(im.get_size())
    peak=c.r+c.g+c.b
 print("Sky ",im.get_size()," brightest UV ",pos," peak ",peak)
 for d in [.13,.25,.35,.42,.48]: print("sample ",d," ",im.get_pixel(35,int(im.get_height()*d)))
 quit()
