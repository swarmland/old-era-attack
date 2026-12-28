// Kloofendal was photographed with a high sun. Align its azimuth and
// elevation to the afternoon light for both the sky and reflection rays.
uniform sampler2D vault : repeat_enable,filter_linear_mipmap;
vec3 sky_light(vec3 d,float lod){
 float u=.596+atan(d.z,d.x)/TAU-.3833;
 float v=.5-atan(d.y*1.78,length(d.xz))/PI;
 vec3 radiance=textureLod(vault,vec2(u,clamp(v,.001,.498)),lod).rgb;
 vec3 sky=pow(1.-exp(-radiance*vec3(2.73,2.83,2.68)),vec3(.48));
 float haze=1.-smoothstep(.015,.32,d.y);
 return mix(sky,vec3(.964,.86,.738),haze*.49);
}
