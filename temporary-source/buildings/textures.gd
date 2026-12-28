extends SceneTree
func _initialize():
 var files={"blocks_diff":"ashlar.png","blocks_nor_gl":"limestone.png"}
 for key in ["cliff","planks"]:
  for suffix in ["diff","nor_gl"]:
   files[key+"_"+suffix]=preload("res://surface_maps.gd").MAPS[key]+"_"+suffix+"_1k.jpg"
 for key in files:
  var img=Image.load_from_file("res://art/surfaces/"+files[key])
  img.convert(Image.FORMAT_RGBA8)
  print(key,img.get_size())
  FileAccess.open("res://.tmp/buildings/"+key+".bin",FileAccess.WRITE).store_buffer(img.get_data())
 quit()
