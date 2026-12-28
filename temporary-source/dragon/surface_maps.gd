extends RefCounted
# The double-click launcher runs without an editor import step. Exported
# projects can use Godot's imported version of the same textures.
const MAPS={
 "turf":"leafy_grass", "soil":"grass_path_3", "pavers":"cobblestone_floor_08",
 "cliff":"rock_face_03", "blocks":"castle_wall_slates",
 "planks":"weathered_planks", "bark":"bark_brown_02"
}
static func bind_maps(material,keys):
 for key in keys:
  for suffix in ["diff","nor_gl"]:
   var path="res://art/surfaces/%s_%s_1k.jpg"%[MAPS[key],suffix]
   material.set_shader_parameter(key+"_"+suffix,read(path))

static func read(path):
 if ResourceLoader.exists(path): return load(path)
 var image=Image.new()
 if image.load(path)!=OK:
  push_error("Unavailable surface "+path)
  return null
 image.generate_mipmaps()
 return ImageTexture.create_from_image(image)
