shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
varying vec3 point;
void vertex(){point=VERTEX;}
void fragment(){
 vec3 n=mat3(INV_VIEW_MATRIX)*NORMAL;
 if(n.y<0.) n=-n;
 vec2 uv=vec2(point.x+point.z*.72,point.y+point.z*.23);
 float rock=texture(noise_map,uv*.014).r;
 float grain=texture(noise_map,uv*.061).r;
 float sun=smoothstep(-.26,.94,dot(n,normalize(vec3(-.6,.59,.54)))+.43*(grain-.5));
 float snow=smoothstep(22.,25.,point.y+rock*5.+grain*4.+n.y*3.);
 vec3 granite=mix(vec3(.26,.32,.43),vec3(.65,.57,.52),sun);
 vec3 ice=mix(vec3(.63,.72,.82),vec3(1.,.93,.81),sun);
 vec3 face=mix(granite,ice,snow)*(.85+.17*rock+.11*grain);
 float mist=.27+.56*(1.-smoothstep(2.,22.,point.y));
 ALBEDO=mix(face,vec3(.78,.818,.856),mist);
}
