shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
// Keep these values in step with Impacts.Style.
const float FIRE=1.;
const float FROST=2.;
const float RENEWAL=3.;
const float STORM=4.;
const float FALL=5.;
varying flat float style;
varying flat float kind;
varying flat float age;
varying flat float seed;
varying flat float life;
varying float ribbon;

void vertex(){
 ribbon=0.;
 float i=UV2.x;
 age=INSTANCE_CUSTOM.x;
 style=INSTANCE_CUSTOM.z;
 seed=fract(INSTANCE_CUSTOM.y+i*.618034);
 float k=fract(i*.381+seed*13.71);
 float h=fract(i*.711+seed*5.91);
 vec2 q=UV*2.-1.;
 float radius=length(MODEL_MATRIX[0].xyz);
 // Preserve the gameplay radius on the ground while limiting vertical clutter.
 float size=min(radius,3.5);
 vec3 p=MODEL_MATRIX[3].xyz;
 mat3 camera=mat3(INV_VIEW_MATRIX);
 float angle=i*2.4+INSTANCE_CUSTOM.y*6.28;
 life=clamp((age-.105*h)/(.55+.34*k),0.,1.);
 float t=life;
 if(style==FALL){
  // Delayed dust on landing, with a few drifting sparks above the shoulders.
  kind=8.;
  vec3 drift=vec3(cos(angle),0.,sin(angle));
  if(i<2. || mod(i,3.)<.5){
   life=clamp((age-.48-.1*h)*2.45,0.,1.);
   p+=drift*(.06+.79*life)+camera*vec3(q*vec2(.56,.22)*(.6+life),0.);
   p.y+=life*.16;
  }else{
   kind=4.;
   p+=drift*(.12+.44*t)+camera*vec3(q*vec2(.024,.048),0.);
   p.y+=.42+.72*h+t*(.66+.67*k);
  }
 }else if(i<.5){
  kind=0.;
  p.xz+=q*radius;
 }else if(i<1.5){
  kind=1.;
  p+=camera*vec3(q*size*(.42+.45*age),0.)+vec3(0.,size*.19,0.);
 }else if(style==RENEWAL && i<14.){
  // Pairs of six joined quads wrap the target, narrowing as they rise.
  kind=7.;
  float strand=mod(i,2.);
  ribbon=(floor((i-2.)*.5)+UV.y)/6.;
  float a=INSTANCE_CUSTOM.y*6.28+strand*3.14159+age*4.6-ribbon*3.32;
  float radius_at_tip=.44-.22*ribbon;
  float y=(.035+.81*ribbon)*smoothstep(.0,.43,age)+.19*age;
  p+=size*vec3(cos(a)*radius_at_tip,y+q.x*.048,sin(a)*radius_at_tip);
 }else{
  if(style==RENEWAL) angle+=t*2.82;
  if(style==STORM) angle-=t*1.78;
  vec3 d=vec3(cos(angle),0.,sin(angle));
  vec3 up=vec3(0.,1.,0.);
  vec3 axis=up;
  vec2 scale=vec2(0.);
  if(style==FIRE && (i<7. || mod(i,5.)<.5)){
   // Hot pockets expand and cool as they rise and drift downwind.
   kind=2.;
   p+=d*size*(.085+(.13+.41*h)*sqrt(t));
   p+=size*vec3(t*t*.26,.07+t*(.32+.53*k),0.);
   scale=vec2(.165+.148*h,.258+.152*k)*(.6+sin(t*2.36)*.66);
  }else if(style==FROST && mod(i,3.)>.5){
   kind=3.;
   float growth=smoothstep(0.,.25,t)*(1.-smoothstep(.51,1.,t));
   axis=normalize(up+d*(.21+.86*h));
   scale=vec2(.026+.041*k,.084+.181*h)*growth;
   p+=d*size*(.19+.58*k)+axis*size*scale.y*.77-vec3(0.,.094,0.);
  }else if(style==RENEWAL || (style==0. && mod(i,3.)>.5)){
   kind=4.;
   float reach=(.23+.51*h)*(1.-.64*t);
   p+=size*(d*reach+up*(t*(.46+.62*k)+.036));
   scale=vec2(.02+.027*h,.043+.063*k)*(.72+.28*sin(t*13.+seed*9.));
   axis=normalize(up+cross(up,d)*.51);
  }else if(style==STORM && mod(i,4.)<1.5){
   kind=5.;
   axis=normalize(up+cross(d,up)*.52);
   scale=vec2(.116,.23+.21*h)*sin(3.14159*t);
   p+=d*size*(.28+.5*k)+up*size*(scale.y+.065);
  }else{
   kind=6.;
   float apex=.115+.64*seed;
   vec3 speed=d*(.37+.576*h);
   p+=size*(speed*t+up*4.*t*(1.-t)*apex);
   axis=normalize(speed+up*4.*(1.-2.*t)*apex);
   scale=vec2(.011+.008*k,.032+.092*h)*(1.-.74*t);
  }
  if(kind==2.){
   p+=camera*vec3(q*scale*size,0.);
  }else{
   vec3 side=cross(axis,camera[2]);
   if(dot(side,side)<.0001) side=camera[0];
   if(kind==4.) axis=normalize(axis+camera[1]*.56);
   p+=size*(axis*q.y*scale.y+normalize(side)*q.x*scale.x);
  }
 }
 POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
}

void fragment(){
 vec2 q=UV*2.-1.;
 float r=length(q);
 vec3 tint=COLOR.rgb;
 vec3 white=mix(tint,vec3(1.),.84);
 float a=0.;
 vec3 c=tint;
 float heat=1.-smoothstep(.42,1.,age);
 float fade=smoothstep(.0,.095,life)*(1.-smoothstep(.59,1.,life));
 if(kind<.5){
  float wave=1.-pow(1.-age,5.);
  float edge;
  float noise=texture(noise_map,q*.145+seed).r;
  // A shock front breaks up inside the fixed telegraph. Dissolve the
  // inner glow before it obscures troops standing in overlapping casts.
  edge=abs(r-wave*.927+(noise-.5)*wave*.086);
  edge=max(0.,edge-.18*min(fwidth(r),.055));
  float core=exp(-edge*63.);
  float halo=exp(-edge*11.);
  float bloom=1.-smoothstep(.02,.95,r);
  a=(.75*core+.64*noise*halo+.14*bloom)*heat;
  c=mix(tint,white,core*.82);
  if(style==FIRE){
   float burn=smoothstep(.21,.82,noise+.38*bloom-age*.6);
   c=mix(vec3(.92,.102,.006),vec3(1.,.79,.16),max(core,burn));
   float embers=smoothstep(.62,.83,noise)*(1.-smoothstep(.14,.81,r));
   a+=.31*burn*bloom*heat+.23*embers*heat;
   c=mix(c,vec3(.58,.074,.013),age*(1.-core));
  }else{
   // A second wave travels inwards for renewal and outwards for attacks.
   float inner=style==RENEWAL?.82*(1.-age):.76*wave;
   float angle=atan(q.y,q.x+.00001);
   float rays=pow(abs(cos(angle*(style==FROST?6.:10.)+age*1.24)),12.);
   a+=heat*(.38*exp(-abs(r-inner)*84.)+.32*rays*halo);
  }
  a*=1.-smoothstep(.952,1.,r);
 }else if(kind<1.5){
  a=exp(-5.8*r*r)*max(0.,1.-age*3.8);
  c=white;
 }else if(kind<2.5){
  vec2 flow=vec2(seed,-life*.137);
  float n=texture(noise_map,q*.049+flow).r;
  float grain=texture(noise_map,q*.139+flow*1.61).r;
  // Shear hot gas as it rises. Erode the outer smoke more quickly
  // than the bright core, keeping the footprint inside the original card.
  vec2 plume=q*vec2(1.15,.84);
  plume.x+=q.y*(n-.5)*.73;
  float curl=texture(noise_map,plume*.24+flow*2.4+vec2(grain,n)*.09).r;
  float density=.52*n+.32*grain+.16*curl+.4-.82*length(plume);
  density+=.22*(curl-.5)*smoothstep(.19,.87,r);
  float burn=smoothstep(.14,.74,density-.56*life);
  vec3 smoke=mix(vec3(.13,.11,.14),vec3(.43,.395,.375),n);
  vec3 fire=mix(vec3(1.,.115,.009),vec3(1.,.93,.39),burn*burn);
  c=mix(smoke,fire,smoothstep(.07,.52,burn));
  a=fade*smoothstep(.089,.52,density)*(.34+.50*burn)*(1.-smoothstep(.76,1.,r));
 }else if(kind<3.5){
  float edge=abs(q.x)+abs(q.y+.26)*.78;
  float facet=step(.0,q.x+.22*q.y);
  c=mix(vec3(.066,.34,.67),white,.31+.48*facet+.2*q.y);
  c+=vec3(.49)*exp(-abs(q.x+.22*q.y)*21.);
  a=.92*fade*(1.-smoothstep(.89,1.,edge));
 }else if(kind<4.5){
  float star=abs(q.x*q.y);
  float glow=exp(-r*r*4.);
  c=mix(tint,white,glow);
  a=(.48*glow+.87*exp(-star*56.))*fade*(1.-smoothstep(.29,1.,r));
 }else if(kind<5.5){
  float u=q.y*5.+seed*17.;
  float kink=texture(noise_map,vec2(u*.026,seed+floor(age*14.)*.083)).r;
  float arc=abs(q.x-(kink-.5)*1.36);
  c=mix(vec3(.48,.092,.93),white,exp(-arc*9.));
  a=(.56*exp(-arc*5.)+.97*exp(-arc*36.))*fade*(1.-smoothstep(.71,1.,abs(q.y)));
 }else if(kind>7.5){
  float dust=texture(noise_map,q*.24+seed+vec2(0.,life*.13)).r;
  c=mix(vec3(.24,.18,.13),vec3(.68,.60,.46),dust);
  a=fade*(1.-smoothstep(.18,1.,r))*dust*.49;
 }else if(kind>6.5){
  float soft=abs(q.x);
  float tip=sin(ribbon*3.14159);
  c=mix(vec3(.04,.88,.54),white,exp(-soft*7.));
  a=(.83*exp(-soft*8.)+.32*exp(-soft*2.7))*tip*heat*smoothstep(.0,.17,age);
 }else{
  c=style==FIRE?mix(vec3(1.,.27,.016),vec3(1.,.95,.58),life):white;
  a=fade*(1.-smoothstep(.16,.98,r));
 }
 ALBEDO=c;
 ALPHA=clamp(a,0.,1.);
}
