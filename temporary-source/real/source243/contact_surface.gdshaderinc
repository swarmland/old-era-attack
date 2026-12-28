// Compare the opaque surface under this pixel with a slope-following patch.
// Sample only the area of the patch. Grass, paving and small stones receive
// contact, while a foreground character or wall rejects it.
uniform sampler2D floor_depth : hint_depth_texture, repeat_disable, filter_nearest;
varying vec3 patch_world;
varying flat vec3 patch_right;
varying flat vec3 patch_forward;
vec3 surface_offset(vec2 uv,mat4 inv_projection,mat4 inv_view){
 float z=textureLod(floor_depth,uv,0.).r;
 #if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 z=z*2.-1.;
 #endif
 vec4 point=inv_projection*vec4(uv*2.-1.,z,1.);
 vec3 offset=(inv_view*vec4(point.xyz/point.w,1.)).xyz-patch_world;
 return vec3(dot(offset,patch_right),dot(offset,patch_forward),offset.y);
}
