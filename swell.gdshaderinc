// The surface pass and reflected rays must see the same tilted wave face.
// Lower tiers stop at the two broad bands. Leave the depth plane flat so
// the shoreline, boat waterlines and depth-based reflection mask agree.
vec3 ocean_normal(sampler2D field,vec2 p,float time,bool chop,out vec3 bands){
 vec2 wind=vec2(p.x+.51*p.y,p.y-.46*p.x);
 float swell=texture(field,wind*vec2(.008,.023)+vec2(.001,-.007)*time).r;
 float eddy=texture(field,p*vec2(.061,.113)+vec2(.006,.029)*time).r;
 float crest=eddy;
 float phase=dot(wind,vec2(.19,1.63))-time*1.45+swell*5.;
 vec2 slope=vec2(swell-.5,eddy-.5)*.17+vec2(-.017,.035)*cos(phase);
 if(chop){
  crest=texture(field,wind*vec2(.18,.45)+vec2(-.043,.073)*time).r;
  float chop2=texture(field,p*vec2(.49,1.18)+vec2(.037,-.115)*time).r;
  slope+=vec2(crest-eddy,chop2-swell)*vec2(.159,.205);
 }
 bands=vec3(swell,eddy,crest);
 return normalize(vec3(slope.x,1.,slope.y));
}
