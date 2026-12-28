shader_type spatial;
render_mode cull_disabled,depth_draw_never,shadows_disabled;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
varying flat float age;
varying flat float layer;
varying flat float seed;

void vertex(){
 layer=UV2.x;
 seed=fract(INSTANCE_CUSTOM.y+layer*.618034);
 age=INSTANCE_CUSTOM.x;
 vec2 q=UV*2.-1.;
 vec3 p=MODEL_MATRIX[3].xyz;
 float angle=layer*2.4+INSTANCE_CUSTOM.y*TAU;
 vec2 outwards=vec2(cos(angle),sin(angle));
 if(layer<3.){
  // Carry suspended sawdust out from the wall on a light crosswind.
  p.xz+=outwards*(.019+.27*age)+vec2(.32,.12)*age;
  p+=INV_VIEW_MATRIX[2].xyz*.032;
  p.y+=age*(.34+.48*seed);
  p+=mat3(INV_VIEW_MATRIX)*vec3(q*(.095+.47*age),0.);
 }else{
  float t=age*.61;
  p.xz+=outwards*t*(.58+1.14*seed);
  p.y+=t*(.58+seed-4.905*t);
  vec2 axis=vec2(cos(angle+age*13.),sin(angle+age*13.));
  vec2 shard=axis*q.x*.037+vec2(-axis.y,axis.x)*q.y*.009;
  p+=mat3(INV_VIEW_MATRIX)*vec3(shard,0.);
 }
 POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
}
void fragment(){
 vec2 q=UV*2.-1.;
 float n=texture(noise_map,UV*.22+vec2(seed,age*.084)).r;
 float opacity=1.-smoothstep(.27,1.,age);
 if(layer<3.){
  opacity*=.61*smoothstep(.19,.73,n)*(1.-smoothstep(.16,.96,length(q)));
 }else{
  opacity*=1.-smoothstep(.71,1.,abs(q.x)+.37*abs(q.y));
 }
 ALBEDO=mix(vec3(.39,.279,.16),vec3(.8,.704,.55),n);
 EMISSION=ALBEDO*.056;
 ALPHA=opacity;
}
