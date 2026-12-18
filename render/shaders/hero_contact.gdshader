shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, depth_test_disabled, cull_disabled;
#include "res://render/shaders/contact_surface.gdshaderinc"

uniform vec3 left_ankle;
uniform vec3 right_ankle;
uniform float prone;
uniform vec2 grade;
varying vec2 floor_point;

void vertex(){
 floor_point=VERTEX.xz*1.24;
 VERTEX.y+=dot(grade,VERTEX.xz);
 patch_world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 patch_right=MODEL_MATRIX[0].xyz/max(.001,dot(MODEL_MATRIX[0].xyz,MODEL_MATRIX[0].xyz));
 patch_forward=MODEL_MATRIX[2].xyz/max(.001,dot(MODEL_MATRIX[2].xyz,MODEL_MATRIX[2].xyz));
}

// Keep a soft penumbra underneath a lifted boot. Its contact core vanishes
// first, so a planted foot stays visibly heavier than a swinging one.
float contact(vec3 foot,vec2 floor_at){
 float lift=smoothstep(.125,.46,foot.y);
 vec2 delta=floor_at-foot.xz-vec2(0.,.046);
 vec2 q=delta/(vec2(.162,.27)+.13*lift);
 float core=1.-smoothstep(.03,1.,dot(q,q));
 float penumbra=1.-smoothstep(.0,.16+lift*.13,dot(delta,delta));
 return (.69*core+.165*penumbra)*(1.-.97*lift);
}

void fragment(){
 vec3 offset=surface_offset(SCREEN_UV,INV_PROJECTION_MATRIX,INV_VIEW_MATRIX);
 float receive=1.-smoothstep(.128,.386,abs(offset.z));
 vec2 floor_at=floor_point+offset.xy*1.24;
 vec2 body=(floor_at-vec2(.0,.11*prone))/mix(vec2(.59,.48),vec2(.46,1.12),prone);
 float air=smoothstep(.18,1.,min(left_ankle.y,right_ankle.y));
 float base=(1.-smoothstep(.0,1.,dot(body,body)))*mix(.275,.71,prone)*(1.-.79*air);
 float pair=max(contact(left_ankle,floor_at),contact(right_ankle,floor_at));
 float edge=1.-smoothstep(.97,1.23,max(abs(floor_point.x),abs(floor_point.y)));
 ALBEDO=vec3(.044,.039,.055);
 ALPHA=(base+pair*(1.-base))*edge*receive;
}
