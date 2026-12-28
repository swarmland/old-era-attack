shader_type spatial;
render_mode cull_disabled;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
varying float hot;
varying float salt;
varying float layer;
varying vec3 soil;
void vertex(){
 float age=INSTANCE_CUSTOM.x;
 float angle=TAU*INSTANCE_CUSTOM.y;
 mat2 rot=mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)));
 float seconds=INSTANCE_CUSTOM.w;
 float settle=1.-smoothstep(.42+UV2.y*.18,1.,age);
 salt=UV2.y;
 layer=UV2.x;
 soil=VERTEX;
 float scale=length(MODEL_MATRIX[0].xyz);
 if(layer>5.5){
  float r=length(soil.xz);
  float form=smoothstep(.24,.46,seconds)*(1.-smoothstep(.57,.94,age));
  float depth=mix(.055,.0,smoothstep(.09,.375,r))*form;
  VERTEX.y=(-.042+.001*smoothstep(.34,.39,r))/scale-depth;
  NORMAL=normalize(vec3(-soil.x*.54*form,1.,-soil.z*.54*form));
  hot=1.-smoothstep(.68,4.6,seconds);
  if(INSTANCE_CUSTOM.z<.5) VERTEX=vec3(0.);
 }else if(layer>=2.){
  float lift=smoothstep(.0,.28,seconds)*(1.-smoothstep(.5,1.,age));
  // Break up the lip with low saddles where the turf tore away.
  float breach=smoothstep(.19,.86,sin(soil.z*13.+soil.x*7.)*.62+.45*sin(soil.x*22.-soil.z*5.));
  VERTEX.y=mix(-.059,min(VERTEX.y,VERTEX.y*mix(.66,.18,breach))-.012*breach,lift);
  VERTEX.xz=rot*VERTEX.xz;
  hot=(1.-smoothstep(.27,3.72,seconds))*step(.51,salt);
 }else{
  float t=clamp((seconds-.12*salt)/(.32+.55*layer),0.,1.);
  vec2 origin=UV*t*(1.+.33*salt*(1.-t));
  VERTEX.xz=rot*(origin+(VERTEX.xz-UV)*settle*.58);
  VERTEX.y=(VERTEX.y*.59+(.41+.58*layer+.56*salt)*t*(1.-t))*settle-.02;
  VERTEX.y-=.16*(1.-smoothstep(.0,.09,t));
  hot=(1.-smoothstep(.42,2.95,seconds))*step(.59,layer);
 }
 if(layer<5.5) NORMAL.xz=rot*NORMAL.xz;
 if(COLOR.a>.001){
  float heading=(COLOR.b-.5)*TAU;
  vec2 axis=vec2(cos(heading),sin(heading));
  vec2 delta=VERTEX.xz*scale-(COLOR.rg-.5)*10.;
  float gap=length(delta-axis*clamp(dot(delta,axis),-.84,.84));
  float pressure=COLOR.a*(1.-smoothstep(.46,1.04,gap));
  // Loose material fills the gap below the resting flank.
  float rested=layer>=2.?1.:smoothstep(.42,.89,seconds);
  float seat=layer>5.5?-.043/scale:min(VERTEX.y,-.039/scale);
  VERTEX.y=mix(VERTEX.y,seat,pressure*rested);
 }
}
void fragment(){
 float fleck=texture(noise_map,soil.xz*3.8+soil.y*.63).r;
 float crack=texture(noise_map,soil.xz*1.45).r;
 float shade=.62+.54*fleck+.31*salt;
 vec3 loam=mix(vec3(.078,.056,.042),vec3(.32,.228,.142),crack)*shade;
 vec3 turf=mix(vec3(.169,.119,.067),vec3(.32,.245,.126),salt);
 float glow=smoothstep(.36,.76,fleck+.43*(crack-.5));
 if(layer>5.5){
  float rim=smoothstep(.19,.4,length(soil.xz));
  float flakes=smoothstep(.33,.76,fleck+.31*(crack-.5));
  vec3 ash=mix(vec3(.138,.114,.095),vec3(.372,.341,.291),flakes);
  ALBEDO=ash*(.83+.17*rim);
  // Hot seams sit between the cooler flakes. Modulate brightness,
  // never position, as each exposed patch cools.
  float seam=1.-smoothstep(.016,.095,abs(crack-.54+.24*(fleck-.5)));
  float pulse=.88+.12*sin(TIME*6.+37.*crack+19.*fleck);
  float heat=seam*smoothstep(.31,.59,fleck)+.18*smoothstep(.4,.81,crack);
  EMISSION=ash*.26+hot*pulse*vec3(2.4,.52,.046)*heat;
 }else if(layer>=2.){
  float top=smoothstep(-.027,.089,soil.y+.092*(fleck-.5));
  float cinder=smoothstep(.3,.79,crack+.21*(fleck-.5));
  vec3 ash=mix(vec3(.084,.064,.05),vec3(.274,.24,.207),cinder);
  ALBEDO=mix(ash,loam,top*.74)*(.7+.51*fleck);
  ALBEDO=mix(ALBEDO,turf*shade,top*(layer<2.5?.17:.57));
  EMISSION=hot*vec3(1.56,.283,.021)*glow*(1.-.73*top);
 }else{
  ALBEDO=mix(loam,vec3(.38,.345,.284),salt*.52);
  EMISSION=hot*vec3(.92,.179,.016)*(.11+.66*glow);
 }
 ROUGHNESS=.96;
}
