extends SceneTree
func _initialize():
 for path in ["water","meadow","daylight","low_ground","enamel"]:
  var shader=load("res://"+path+".gdshader")
  print(path," ",shader.get_shader_uniform_list().size())
 var land=preload("res://landscape.gd").new()
 land.noise_map.get_image().save_png("res://.tmp/water/noise.png")
 land.skyline.get_image().save_png("res://.tmp/water/skyline.png")
 var img=land.vault.get_image()
 img.convert(Image.FORMAT_RGBAF)
 FileAccess.open("res://.tmp/water/sky.bin",FileAccess.WRITE).store_buffer(img.get_data().slice(0,img.get_width()*img.get_height()*16))
 print(img.get_size())
 quit()
