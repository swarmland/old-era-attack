shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
#include "res://.tmp/visual4/original/range.gdshaderinc"
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform sampler2D cliff_diff : repeat_enable,filter_linear_mipmap;
varying vec3 point;
void vertex(){
 point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 point.y=range_sample(point.xz).r*114.-1.;
 VERTEX.y=point.y;
}
void fragment(){
 vec4 s=range_sample(point.xz);
 vec3 w=pow(abs(range_normal(s)),vec3(4.));
 w/=max(.001,dot(w,vec3(1.)));
 vec3 q=point*.157;
 q.y=-q.y+.32*q.x+.21*q.z;
 float grain=texture(noise_map,q.xy*.35+q.z*.19).r;
 vec3 detail=texture(cliff_diff,q.zy).rgb*w.x+texture(cliff_diff,q.xz).rgb*w.y+texture(cliff_diff,q.xy).rgb*w.z;
 float strata=texture(noise_map,vec2(point.x*.018,point.y*.219+point.x*.067+point.z*.092+grain*.22)).r;
 vec3 rock=alpine(point,s,(.32+detail*1.44)*(.64+.8*strata),grain,CAMERA_POSITION_WORLD);
 float cloud=texture(noise_map,point.xz*.012+vec2(TIME*.002,.0)).r;
 float mist=smoothstep(.27,.74,cloud)*(1.-smoothstep(1.,14.,abs(point.y-11.-grain*4.)));
 ALBEDO=mix(rock,vec3(.79,.83,.87),mist*.23);
}
