// The surface pass and reflected rays must see the same tilted wave face.
// Lower tiers stop at the two broad bands. Leave the depth plane flat so
// the shoreline, boat waterlines and depth-based reflection mask agree.
uniform sampler2D swell_map : repeat_enable,filter_linear_mipmap;
vec3 ocean_normal(sampler2D field,vec2 p,float time,bool chop,float footprint,out vec3 bands,out vec2 caustics){
 caustics=vec2(.39);
 vec2 wind=vec2(p.x+.51*p.y,p.y-.46*p.x);
 float swell=texture(field,wind*vec2(.008,.023)+vec2(.001,-.007)*time).r;
 float eddy=texture(field,p*vec2(.061,.113)+vec2(.006,.029)*time).r;
 float crest=eddy;
 float phase=dot(wind,vec2(.19,1.63))-time*1.45+swell*5.;
 // Fade periodic slopes before the projected water spans half a wave
 // per pixel. Mipmaps already filter the irregular wave textures.
 float resolved=1.-smoothstep(.46,1.62,footprint);
 vec2 slope=vec2(swell-.5,eddy-.5)*.17+vec2(-.017,.035)*cos(phase)*resolved;
 if(chop){
  crest=texture(field,wind*vec2(.18,.45)+vec2(-.043,.073)*time).r;
  // Two crossing wave trains transport their refracted light together.
  vec2 wave_uv=p/12.+.011*vec2(swell,eddy);
  vec4 a=texture(swell_map,wave_uv+vec2(.008,-.022)*time);
  vec4 b=texture(swell_map,vec2(-wave_uv.y,wave_uv.x)*1.31+vec2(.011,.009)*time);
  slope+=(a.rg-.5)*.233+vec2(b.g-.5,.5-b.r)*.141;
  slope+=vec2(crest-eddy,eddy-swell)*.074;
  caustics=mix(a.ba,b.ab,.41);
 }
 slope*=1.-smoothstep(1.6,5.4,footprint);
 bands=vec3(swell,eddy,crest);
 return normalize(vec3(slope.x,1.,slope.y));
}
