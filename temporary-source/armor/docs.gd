extends SceneTree
func _initialize():
 var img=Image.load_from_file("res://.tmp/armor/shop.png")
 quit(img.save_webp("res://art/armory/armory.webp",false,.95))
