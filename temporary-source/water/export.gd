extends SceneTree
func dump_map(key,img):
 img.clear_mipmaps()
 img.convert(Image.FORMAT_RGBA8)
 FileAccess.open("res://.tmp/water/"+key+".bin",FileAccess.WRITE).store_buffer(img.get_data())
 print(key," ",img.get_size())
func _initialize():
 var land=preload("res://landscape.gd").new()
 dump_map("noise_map",land.noise_map.get_image())
 dump_map("skyline",land.skyline.get_image())
 dump_map("trails",preload("res://causeways.gd").bake())
 var names={"soil":"grass_path_3","turf":"leafy_grass","pavers":"cobblestone_floor_08"}
 for key in names:
  for suffix in ["diff","nor_gl"]:
   dump_map(key+"_"+suffix,Image.load_from_file("res://art/surfaces/"+names[key]+"_"+suffix+"_1k.jpg"))
 for key in ["sward","watershed","swell"]:
  dump_map(key,Image.load_from_file("res://art/surfaces/"+key+".png"))
 quit()
