shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D noise_map : repeat_enable, filter_linear_mipmap;
uniform float print_clock;
varying flat float age;
varying flat float seconds;
varying flat float seed;
varying flat float layer;
varying flat float mounted;
varying flat float stone;
varying flat float near_eye;
void vertex(){
 // The longest print lasts 8.4 seconds. Bound the clock to preserve precision.
 seconds=mod(print_clock-INSTANCE_CUSTOM.x+32.,32.);
 age=seconds*INSTANCE_CUSTOM.w;
 mounted=mod(INSTANCE_CUSTOM.z,2.);
 stone=step(1.5,INSTANCE_CUSTOM.z);
 seed=INSTANCE_CUSTOM.y;
 layer=UV2.x;
 vec2 q=UV*2.-1.;
 vec3 p=MODEL_MATRIX[3].xyz;
 // At command height the tread collapses into just a few pixels.
 // Keep the edge of the disturbed soil readable around it.
 float map=PROJECTION_MATRIX[3][3];
 // Nearby heel puffs can fill the entire view as a formation passes.
 // Thin the airborne layer while leaving the tread at full contrast.
 near_eye=(1.-map)*(1.-smoothstep(3.,14.,distance(p,INV_VIEW_MATRIX[3].xyz)));
 float pixel=map*2./(PROJECTION_MATRIX[1][1]*VIEWPORT_SIZE.y);
 if(layer<.5){
  vec2 mark=vec2(.137+.056*mounted,.238);
  mark+=min(.11,pixel*2.35)*vec2(.83,1.);
  p+=mat3(MODEL_MATRIX)*vec3(q.x*mark.x,0.,-q.y*mark.y);
 }else{
  // A heavy puff breaks off behind the heel before the finer dust
  // drifts with the breeze. Both share the footprint transform.
  float plume=step(1.5,layer);
  float life=mix(.39,1.14,plume);
  float t=min(1.,seconds/life);
  vec2 forward=MODEL_MATRIX[2].xz;
  vec2 side=MODEL_MATRIX[0].xz;
  float loose=fract(seed*19.73);
  float spread=mix(.12,.31,plume);
  p.xz-=forward*(.06+(.18+.21*mounted+.19*loose)*t*(2.-t));
  p.xz+=side*(loose-.5)*spread*(1.+t)+vec2(.41,.13)*seconds*plume;
  p.y+=.08+mix(.19*sin(t*PI),(.47+.26*seed)*sqrt(t),plume)*(1.-.37*near_eye);
  float birth=smoothstep(.015,.12,seconds);
  float extent=mix(.154+.19*t,.21+.47*t,plume)*(.84+.28*mounted+.23*loose);
  extent+=min(.26,pixel*5.2)*(.6+.4*plume);
  // Pull the trailing dust clear of the moving unit in command
  // view. Keep the dense heel puff close to its point of origin.
  p.xz-=forward*map*(.31+.48*plume)*t;
  extent+=map*plume*.29*t;
  extent*=1.-near_eye*(.12+.16*plume);
  vec2 sheet=q*vec2(extent,extent*mix(.56,.82,plume))*birth;
  if(seconds>=life) sheet=vec2(0.);
  p+=mat3(INV_VIEW_MATRIX)*vec3(sheet,0.);
 }
 POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
}
void fragment(){
 vec2 q=UV*2.-1.;
 float grit=texture(noise_map,UV*.45+seed).r;
 float edge=dot(q,q)+.43*(grit-.5);
 if(layer<.5){
  // Rounded toe and square heel. The open heel of a hoof faces backwards.
  vec2 toe=(q-vec2(.0,-.32))*vec2(1.46,1.74);
  vec2 heel=abs(q-vec2(0.,.52))*vec2(1.96,3.17);
  float boot=min(length(toe),max(heel.x,heel.y));
  vec2 shoe=q*vec2(1.23,1.26);
  float hoof=max(abs(length(shoe)-.76)*3.9,(q.y-.17)*2.9);
  float dirt=texture(noise_map,UV*.108+seed*.39).r;
  float stamp=mix(boot,hoof,mounted)+.68*(grit-.5)+.39*(dirt-.5);
  float cover=1.-smoothstep(.56,1.18,stamp);
  float scuff=(1.-smoothstep(.23,1.04,edge))*smoothstep(.27,.67,grit);
  // A compressed, dark tread bordered by a sliver of lifted earth.
  float bevel=smoothstep(.7,1.,stamp)*(1.-smoothstep(1.,1.42,stamp));
  float highlight=bevel*(.46+.45*q.x-.17*q.y);
  vec3 earth=mix(vec3(.093,.063,.028),vec3(.259,.188,.102),grit);
  earth+=vec3(.51,.393,.22)*highlight;
  ALBEDO=mix(earth,vec3(.083,.071,.054)+.14*grit,stone);
  ALPHA=mix(min(.83,.81*cover+.35*scuff+.39*bevel)*(.49+.31*seed+.32*dirt),.31*scuff+.63*cover,stone)*(1.-smoothstep(.17,1.,age));
 }else{
  float plume=step(1.5,layer);
  float drift=texture(noise_map,UV*.17+vec2(seed,.19*seconds)).r;
  float puff=smoothstep(.21,.64,.48*grit+.52*drift);
  float fade=1.-smoothstep(.12+.16*plume,mix(.39,1.14,plume),seconds);
  vec3 dust=mix(vec3(.59,.45,.29),vec3(1.,.89,.69),puff);
  dust=mix(dust,vec3(.54,.497,.43),stone);
  ALBEDO=mix(dust,dust*vec3(.65,.68,.73),near_eye);
  fade*=1.-near_eye*(.49+.22*plume);
  ALPHA=min(1.,(.84+.13*mounted)*puff*(1.+.47*PROJECTION_MATRIX[3][3]))*(1.-smoothstep(.03,1.,edge))*fade*(1.-.63*stone);
 }
}
