shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D noise_map : repeat_enable,filter_linear;
varying flat float kind;
varying flat float age;
varying flat float seed;
varying flat float heat;
void vertex(){
 float i=UV2.x;
 age=INSTANCE_CUSTOM.x;
 seed=fract(INSTANCE_CUSTOM.y+i*.618);
 vec2 q=UV*2.-1.;
 float r=length(MODEL_MATRIX[0].xyz);
 vec3 p=MODEL_MATRIX[3].xyz;
 mat3 camera=mat3(INV_VIEW_MATRIX);
 float angle=i*2.4+INSTANCE_CUSTOM.y*6.;
 float k=fract(sin(i*12.57+seed)*725.61);
 vec3 d=vec3(cos(angle),0.,sin(angle));
 heat=1.-smoothstep(.43,.98,age);
 if(i<.5){
  kind=0.;
  p+=vec3(q.x,0.,q.y)*r;
 }else if(i<1.5){
  kind=1.;
  p+=camera*vec3(q*r*(.32+age*.55),0.)+vec3(0.,r*.21,0.);
 }else if(i<6.){
  kind=2.;
  p+=d*r*(.11+age*.38)+vec3(0.,(.07+age*(.28+.46*k))*r,0.);
  p+=camera*vec3(q*r*(.17+.26*age),0.);
 }else{
  kind=3.;
  float life=.48+.52*k;
  float t=min(1.,age/life);
  float apex=min(r,4.)*(.13+.62*seed);
  vec3 speed=d*r*(.35+.61*k);
  p+=speed*t+vec3(0.,4.*t*(1.-t)*apex,0.);
  vec3 axis=normalize(speed+vec3(0.,4.*(1.-2.*t)*apex,0.));
  vec3 side=normalize(cross(axis,camera[2])+vec3(.0001));
  p+=(axis*q.y*.21+side*q.x*.036)*(1.-t)*min(2.,r*.51);
  heat=1.-smoothstep(.58,1.,t);
 }
 POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
}
void fragment(){
 vec2 q=UV*2.-1.;
 float r=length(q);
 vec3 tint=COLOR.rgb;
 vec3 white=mix(tint,vec3(1.),.76);
 float a=0.;
 vec3 c=tint;
 if(kind<.5){
  float wave=1.-pow(1.-age,4.);
  float edge=abs(r-wave*.95);
  float noise=texture(noise_map,q*.36+seed).r;
  a=(.82*exp(-edge*48.)+noise*.54*exp(-edge*7.)+.29*(1.-smoothstep(.0,.92,r)))*heat;
  c=mix(tint,white,exp(-edge*66.));
 }else if(kind<1.5){
  a=exp(-4.8*r*r)*max(0.,1.-age*2.6);
  c=white;
 }else if(kind<2.5){
  vec2 drift=vec2(seed,age*.41);
  float n=.69*texture(noise_map,q*.19+drift).r+.31*texture(noise_map,q*.52-drift).r;
  float mask=smoothstep(.02,.42,n+.18-r*.8);
  float burn=smoothstep(.0,.37,n-age*.87);
  c=mix(vec3(.18,.195,.23)+tint*.16,mix(tint,white,burn*burn),burn);
  a=mask*heat*(.36+.41*burn);
 }else{
  c=mix(tint,white,.58);
  a=heat*(1.-smoothstep(.05,.98,r));
 }
 ALBEDO=c;
 ALPHA=a;
}
