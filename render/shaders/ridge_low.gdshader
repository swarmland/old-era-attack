shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
#include "res://render/shaders/range.gdshaderinc"
varying vec3 point;
void vertex(){
 point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 point.y=range_sample(point.xz).r*30.-.16;
 VERTEX.y=point.y;
}
void fragment(){
 ALBEDO=alpine(point,range_sample(point.xz),vec3(.91),.5,CAMERA_POSITION_WORLD);
}
