shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, shadows_disabled;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
varying flat float age;
varying flat float flame;
varying flat float seed;
void vertex(){
 age=INSTANCE_CUSTOM.x;
 flame=INSTANCE_CUSTOM.z;
 seed=INSTANCE_CUSTOM.y;
 vec3 along=-MODEL_MATRIX[2].xyz;
 vec3 crosswise=cross(normalize(along),INV_VIEW_MATRIX[2].xyz);
 if(dot(crosswise,crosswise)<.0001) crosswise=INV_VIEW_MATRIX[0].xyz;
 float width=flame>1.5?1.1:flame>.5?.38+UV.y*min(3.42,length(along)*.47):.19;
 vec3 pos=MODEL_MATRIX[3].xyz+along*(UV.y-.5)+normalize(crosswise)*(UV.x-.5)*width;
 POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(pos,1.);
}
void fragment(){
 float d=abs(UV.x*2.-1.);
 if(flame>1.5){
  float u=UV.y*14.;
  float key=seed*53.+floor(age*5.);
  vec2 knots=fract(sin(vec2(floor(u),floor(u)+1.)+key)*4375.1)-.5;
  float delta=mix(knots.x,knots.y,fract(u))*sin(UV.y*3.14159);
  d=abs(UV.x*2.-1.+delta);
  ALBEDO=mix(COLOR.rgb,vec3(.87,.96,1.),exp(-d*18.));
  ALPHA=(exp(-d*26.)+.42*exp(-d*6.))*(1.-age*age);
 }else if(flame>.5){
  // Advect two scales of turbulence from the mouth towards the hit.
  vec2 uv=vec2(UV.x*.086+seed,UV.y*.28-age*.79);
  float eddy=texture(noise_map,uv).r;
  float detail=texture(noise_map,uv*2.68+vec2(age*.08,seed)).r;
  // Curl the hot core down the length of the jet. Turbulent tongues
  // widen as they leave the muzzle, then cool behind the front.
  vec2 swirl=texture(noise_map,uv*1.74+vec2(.12*age,.17)).rg;
  float lick=texture(noise_map,uv*4.41+.21*swirl+vec2(seed,age)).r;
  d=abs(2.*UV.x-1.+.37*(swirl.r-.5)*UV.y+.23*(detail-.5));
  float front=smoothstep(-.16,.03,age*4.-UV.y);
  float tail=1.-smoothstep(.22,.85,age-UV.y*.16);
  float fuel=clamp(1.-d*1.19+(eddy-.5)*1.48+(detail-.5)*.52+.63*(lick-.5)-.21*UV.y,0.,1.);
  vec3 fire=mix(vec3(.96,.083,.006),vec3(1.,.48,.028),smoothstep(.12,.68,fuel));
  ALBEDO=mix(fire,vec3(1.,.94,.62),smoothstep(.64,1.,fuel));
  float tip=1.-smoothstep(.79,1.,UV.y+.08*(1.-fuel));
  float boundary=1.-smoothstep(.69,.99,abs(2.*UV.x-1.));
  float halo=exp(-d*d*4.)*.22;
  ALPHA=tip*front*tail*boundary*(smoothstep(.02,.4,fuel)*(.57+.34*fuel)+halo);
 }else{
  float travel=age*1.44;
  float hot=1.-smoothstep(.0,.235,abs(travel-UV.y));
  // The bright front leaves a short fading trail instead of lighting
  // the entire span at once, especially at close range.
  float behind=travel-UV.y;
  float path=smoothstep(-.11,.02,behind)*(1.-smoothstep(.045,.49,behind));
  ALBEDO=mix(COLOR.rgb,vec3(1.),.55*hot+.44*exp(-d*10.));
  ALPHA=(1.-age)*(.36*path+.87*hot)*exp(-d*(4.-2.*hot));
 }
}
