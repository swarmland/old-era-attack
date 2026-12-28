shader_type sky;
uniform sampler2D vault : repeat_enable,filter_linear_mipmap;
void sky(){
 vec3 d=normalize(EYEDIR);
 // Reproject the panorama so the high sun matches the afternoon shadows.
 float u=.596+atan(d.z,d.x)/TAU-.3833;
 float v=.5-atan(d.y*1.78,length(d.xz))/PI;
 vec3 radiance=texture(vault,vec2(u,clamp(v,.001,.498))).rgb;
 vec3 sky=pow(1.-exp(-radiance*vec3(2.73,2.83,2.68)),vec3(.48));
 float haze=1.-smoothstep(.015,.32,d.y);
 COLOR=mix(sky,vec3(.964,.86,.738),haze*.49);
}
