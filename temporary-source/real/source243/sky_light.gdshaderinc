// Kloofendal was photographed with a high sun. Align its azimuth and
// elevation to the afternoon light for both the sky and reflection rays.
uniform sampler2D skyline : repeat_enable,filter_linear_mipmap;
uniform sampler2D vault : repeat_enable,filter_linear_mipmap;
vec3 sky_light(vec3 d,float lod){
 float u=.596+atan(d.z,d.x)/TAU-.3833;
 float v=.5-atan(d.y*1.78,length(d.xz))/PI;
 vec3 radiance=textureLod(vault,vec2(u,clamp(v,.001,.498)),lod).rgb;
 vec3 sky=pow(1.-exp(-radiance*vec3(2.73,2.83,2.68)),vec3(.48));
 float haze=1.-smoothstep(.015,.32,d.y);
 sky=mix(sky,vec3(.924,.854,.786),haze*.44);
 // Distant ranges are a cylindrical projection shared with water and metals.
 float elevation=d.y/max(.001,length(d.xz));
 const float slope=.42;
 if(elevation<slope){
  vec4 peaks=textureLod(skyline,vec2(u-.2127,clamp(1.-elevation/slope,.002,.998)),lod+.35);
  float air=.18+.46*(1.-smoothstep(-.008,.093,elevation));
  sky=mix(sky,peaks.rgb,peaks.a*(1.-air));
 }
 // Below the panorama, fade the clamped last row into valley haze.
 // This prevents vertical colour streaks on high views over the walls.
 return mix(sky,vec3(.603,.669,.709),1.-smoothstep(-.043,.002,elevation));
}
