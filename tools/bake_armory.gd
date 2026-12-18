extends SceneTree

# Render the game's carried props once. The shop only loads the resulting atlas.
const Arc=preload("res://render/arc.gd")
const TILE=Vector2i(480,180)

func _initialize(): bake.call_deferred()

func bake():
 var source=Arc.new()
 var view=SubViewport.new()
 view.size=TILE*2
 view.transparent_bg=true
 view.own_world_3d=true
 view.msaa_3d=Viewport.MSAA_4X
 root.add_child(view)
 var camera=Camera3D.new()
 view.add_child(camera)
 camera.projection=Camera3D.PROJECTION_ORTHOGONAL
 camera.position=Vector3(0,0,4)
 var env=Environment.new()
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("c2ddff")
 env.ambient_light_energy=1.05
 camera.environment=env
 for angle in [Vector3(-42,-28,0),Vector3(30,150,0)]:
  var sun=DirectionalLight3D.new()
  sun.rotation_degrees=angle
  sun.light_energy=1.65
  view.add_child(sun)
 var prop=MeshInstance3D.new()
 view.add_child(prop)
 var paint=ShaderMaterial.new()
 paint.shader=preload("res://render/shaders/arc_carried.gdshader")
 paint.set_shader_parameter("rune",Arc.COLORS[0])
 prop.material_override=paint
 var atlas=Image.create_empty(TILE.x*3,TILE.y*3,false,Image.FORMAT_RGBA8)
 for i in 9:
  var relics=source.relics
  var body=relics.model(relics.SLOTS[i]) if i in relics.SLOTS else null
  prop.mesh=body if body else source.carried_mesh(source.geometry(i))
  prop.material_override=relics.finish(relics.SLOTS[i],0,Arc.COLORS[0]) if body else paint
  prop.rotation_degrees=Vector3(0,-69,9)
  prop.position=Vector3.ZERO
  var bounds=prop.transform*prop.get_aabb()
  prop.position=-bounds.get_center()
  camera.size=maxf(bounds.size.y,bounds.size.x*TILE.y/TILE.x)*1.08
  view.render_target_update_mode=SubViewport.UPDATE_ONCE
  await RenderingServer.frame_post_draw
  var img=view.get_texture().get_image()
  img.convert(Image.FORMAT_RGBA8)
  img.resize(TILE.x,TILE.y,Image.INTERPOLATE_LANCZOS)
  atlas.blit_rect(img,Rect2i(Vector2i.ZERO,TILE),Vector2i(i%3,i/3)*TILE)
 source.halo.free()
 source.free()
 quit(atlas.save_webp("res://ui/armory.webp",true))
