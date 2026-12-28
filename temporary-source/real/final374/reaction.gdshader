shader_type spatial;
render_mode cull_disabled,depth_draw_never,shadows_disabled;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
varying flat float age;
varying flat float layer;
varying flat float seed;
varying float height_above_ground;
varying flat float strength;

void vertex(){
 layer=UV2.x;
 seed=fract(INSTANCE_CUSTOM.y+layer*.618034);
 age=INSTANCE_CUSTOM.x;
 float t=.58*age;
 vec2 q=UV*2.-1.;
 vec3 p=MODEL_MATRIX[3].xyz;
 float start=p.y;
 float mounted=mod(INSTANCE_CUSTOM.z,2.);
 bool shield=INSTANCE_CUSTOM.z>=4.;
 float energy=mod(INSTANCE_CUSTOM.z,4.)>=2.?1.:.49;
 // The tiny launch interval leaves a visible chip on the first
 // rendered contact frame. Dust still starts at the defender’s feet.
 if(shield && layer>=3.) t+=.018;

 // Reserve enough pixels to resolve the core after coverage filtering.
 // Bound its physical width at maximum strategic zoom.
 vec3 eye=INV_VIEW_MATRIX[2].xyz;
 bool overhead=PROJECTION_MATRIX[3][3]>.5;
 // At command scale a glint narrower than a pair of pixels disappears
 // into the armour. Compensate only for distant orthographic views.
 float span=overhead?1.:max(1.,-(VIEW_MATRIX*vec4(p,1.)).z);
 float pixel=min(.088,2.*span/(abs(PROJECTION_MATRIX[1][1])*VIEWPORT_SIZE.y));
 float distance_fade=overhead?smoothstep(.019,.052,pixel):0.;
 strength=mix(energy,sqrt(energy),distance_fade);
 vec3 push=MODEL_MATRIX[2].xyz;
 vec3 side=MODEL_MATRIX[0].xyz;
 float angle=layer*2.4+INSTANCE_CUSTOM.y*TAU;
 // Emit the flash and the debris from the same point on the breastplate.
 vec3 contact=vec3(0.,1.23+.61*mounted,0.)-push*(.24+.12*mounted);
 if(shield) contact+=vec3(0.,.24,0.)-push*.29-side*.38;
 // Shield contact carries its world-space displacement in the
 // otherwise unused instance color. A white tint keeps the fallback.
 if(shield && COLOR.a<.5) contact=(COLOR.rgb-.5)*6.;
 contact+=eye*(.41+.27*mounted+min(.28,pixel*5.));
 if(layer<3.){
  // Low dust behind the foot taking the load.
  p+=push*(.16+t*energy)+side*(.24*cos(angle));
  p.y+=.07+t*(.16+.31*seed);
  p+=mat3(INV_VIEW_MATRIX)*vec3(q*vec2(.32,.18)*(.46+age*1.7),0.);
 }else if(layer>=12.){
  // Two short-lived parts of the same contact, a hot glint on the
  // visible surface and a broader scatter of light in the disturbed dust.
  float life=1.-smoothstep(.038,.146,t);
  float radius=layer>12.5?max(.34,6.*pixel):max(.136,2.6*pixel);
  if(shield){
   // Keep a small hot spot on the boss up close, with a legible
   // minimum footprint in the tactical camera.
   radius=overhead?max(radius,(layer>12.5?12.:5.4)*pixel):radius*.59;
  }
  // A shield strike flashes at the contact point for an instant.
  // Let the individual filings carry the motion after that.
  if(shield && !overhead){
   radius*=layer>12.5?.67:.49;
   life*=1.-smoothstep(.024,.074,t);
  }
  float extent=radius*strength*sqrt(life);
  vec2 travel=(mat3(VIEW_MATRIX)*push).xy;
  vec2 axis=dot(travel,travel)>.001?normalize(travel):vec2(1.,0.);
  vec2 flare=axis*q.x+vec2(-axis.y,axis.x)*q.y*(layer>12.5?.82:.43);
  p+=contact+mat3(INV_VIEW_MATRIX)*vec3(flare*extent,0.);
 }else{
  // Backscatter from the point of contact, aligned with projected velocity.
  // Vary launch speed independently of the angle. A short exposure
  // tapers behind each leading speck instead of forming uniform spokes.
  float scatter=fract(17.37*seed+layer*.397);
  vec3 velocity=energy*(.55+.62*scatter)*(side*(cos(angle)*6.4)-push*(.85+seed*2.2)+vec3(0.,sin(angle)*4.2+1.65,0.));
  if(shield && !overhead){
   // Shed metal back along the incoming blade. A few heavier chips
   // kick away at lower speed instead of a radial burst on the shield.
   float speed=energy*(.52+.81*scatter);
   velocity=speed*(-push*(3.7+3.6*seed)+side*(3.1*cos(angle))+vec3(0.,1.2+4.3*sin(angle),0.));
  }
  p+=contact+velocity*t;
  p.y-=4.905*t*t;
  p-=eye*(.41+.27*mounted+min(.28,pixel*5.))*smoothstep(.075,.25,t);
  velocity.y-=9.81*t;
  vec2 v=(mat3(VIEW_MATRIX)*velocity).xy;
  vec2 axis=normalize(v+vec2(.0001));
  float width=max(.021,pixel*(1.49+.92*energy));
  float trail=max(.023,1.43*pixel)+min(.23,length(v)*(.014+.026*seed));
  width+=pixel*distance_fade*.82;
  if(shield && !overhead){
   width=max(.007,pixel*(.67+.37*seed));
   trail=.008+min(.091,length(v)*(.005+.008*scatter));
  }
  if(shield && overhead){
   // Thin chips vanish against a sunlit road after downsampling.
   // Separate their heads at launch, then let gravity take over.
   float kick=1.-smoothstep(.045,.18,t);
   p+=mat3(INV_VIEW_MATRIX)*vec3(axis*pixel*(2.+3.75*seed)*kick,0.);
   width=(2.25+.74*seed)*pixel;
   trail=clamp(trail,pixel*(3.+2.*scatter),pixel*6.5);
  }
  if(overhead && !shield) trail+=pixel*strength*(.82+2.45*distance_fade);
  vec2 streak=axis*q.x*trail+vec2(-axis.y,axis.x)*q.y*width;
  p+=mat3(INV_VIEW_MATRIX)*vec3(streak,0.);
 }
 // A delayed spark collapses to a point through the wind-up.
 if(age<0.) p=MODEL_MATRIX[3].xyz;
 height_above_ground=p.y-start;
 POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
}
void fragment(){
 vec2 q=UV*2.-1.;
 float opacity=1.-smoothstep(.29,1.,age);
 if(layer<3.){
  float n=texture(noise_map,UV*.23+vec2(seed,age*.084)).r;
  opacity*=.65*smoothstep(.22,.63,n)*(1.-smoothstep(.16,.96,length(q)));
  ALBEDO=vec3(.56,.45,.33);
  EMISSION=vec3(0.);
 }else if(layer>=12.){
  float fade=1.-smoothstep(.035,.146,age*.58);
  float radius=dot(q,q);
  float core=1.-smoothstep(.01,.93,radius);
  opacity=core*fade*strength;
  ALBEDO=vec3(1.,.81,.43);
  EMISSION=vec3(2.7,1.77,.71);
  if(layer>12.5){
   opacity*=.21*core;
   EMISSION=vec3(1.22,.48,.14);
  }
 }else{
  opacity*=(1.-smoothstep(.15,.44+seed*.23,age))*smoothstep(.0,.12,height_above_ground);
  float head=1.-smoothstep(.03,.61,length(q-vec2(.38,0.)));
  float trail=smoothstep(-1.,.34,q.x)*(1.-smoothstep(.28,.88,q.x));
  trail*=1.-smoothstep(.08,.88,abs(q.y));
  float hot=head*(1.-smoothstep(.12,.55,age));
  opacity*=max(head,trail*.89)*strength;
  ALBEDO=vec3(.87,.36,.09);
  EMISSION=mix(vec3(.94,.22,.032),vec3(2.8,1.93,.79),hot);
 }
 ALPHA=opacity;
}
