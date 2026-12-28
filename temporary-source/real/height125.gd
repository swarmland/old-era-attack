extends Node3D
const Arcana=preload("res://arcana.gd")
func _ready():
 var stage=SubViewport.new()
 stage.size=Vector2i(241,241)
 stage.disable_3d=true
 stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 add_child(stage)
 var tile=ColorRect.new()
 tile.size=stage.size
 var mat=ShaderMaterial.new()
 mat.shader=Shader.new()
 mat.shader.code="""shader_type canvas_item;
render_mode unshaded;
uniform float radius;
uniform float height;
#include "res://summit_profile.gdshaderinc"
void fragment(){
 vec2 d=(UV*241.-120.5)*.1;
 float h=round(profile(d)*10000.);
 COLOR=vec4(floor(h/256.)/255.,mod(h,256.)/255.,0.,1.);
}
"""
 mat.set_shader_parameter("radius",Arcana.RANGE)
 mat.set_shader_parameter("height",Arcana.HEIGHT)
 tile.material=mat
 stage.add_child(tile)
 for frame in 4: await RenderingServer.frame_post_draw
 var image=stage.get_texture().get_image()
 var worst=0.
 var total=0.
 var high=0
 for y in 241:
  for x in 241:
   var pixel=image.get_pixel(x,y)
   var gpu=(pixel.r8*256+pixel.g8)*.0001
   var cpu=Arcana.surface_height(Vector2(x-120,y-120)*.1)
   var error=absf(cpu-gpu)
   worst=maxf(worst,error)
   if error>.001: high+=1
   total+=error
 print("PROFILE ",image.get_size()," max m ",worst," mean m ",total/58081.," over 1 mm ",high)
 get_tree().quit()
