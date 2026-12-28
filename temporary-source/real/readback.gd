extends Node3D
const Field=preload("res://pasture.gd")
func _ready():
 var f=Field.new()
 f.Isles.bake()
 var tex=ImageTexture.create_from_image(f.Isles.surface)
 f.paint.shader=preload("res://pasture.gdshader")
 f.paint.set_shader_parameter("surface",tex)
 var center=Vector2i(28,12)+f.Isles.HALF
 f.plots.append(Vector2(28,12))
 var pixels=f.plot_mask([])
 f.update_plots([])
 await get_tree().process_frame
 await get_tree().process_frame
 var upload=tex.get_image()
 for q in [Vector2i(-4,0),Vector2i(0,3),Vector2i(3,3),Vector2i(0,0)]:
  print("MASK ",q," original ",f.Isles.surface.get_pixelv(center+q).r," CPU ",pixels.get_pixelv(center+q).r," texture ",upload.get_pixelv(center+q).r)
 f.update_plots([])
 await get_tree().process_frame
 print("RESTORE ",tex.get_image().get_pixelv(center).r)
 f.distant.free()
 f.free()
 get_tree().quit()
