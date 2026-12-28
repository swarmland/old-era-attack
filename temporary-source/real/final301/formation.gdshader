shader_type spatial;
render_mode cull_disabled;
varying float flash;
varying float elevation;
void vertex(){
 float cycle=INSTANCE_CUSTOM.x*TAU;
 float step_angle=sin(cycle)*INSTANCE_CUSTOM.y;
 float leg=UV.x;
 bool rider=UV.y>.5;
 bool stagger=INSTANCE_CUSTOM.w<0.;
 if(abs(leg)>.5){
  float a=-step_angle*sign(leg)*(rider?-.49:.54);
  float z=0.;
  if(rider){
   z=abs(leg)>4.?-.628:.628;
   if(z<0.) a=-a;
  }
  vec2 pivot=vec2(rider?1.06:.864,z);
  mat2 bend=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
  VERTEX.yz=pivot+bend*(VERTEX.yz-pivot);
  NORMAL.yz=bend*NORMAL.yz;
  float beat=cos(cycle)*sign(leg)*(z<0.?-1.:1.);
  float lift=.071*max(0.,beat)*INSTANCE_CUSTOM.y;
  if(rider){
   // Match the near rig's loaded diagonal. Undo the vertical arc
   // from swinging a rigid leg about the shoulder on planted beats.
   lift=.123*(1.-smoothstep(-.1,.64,beat))*INSTANCE_CUSTOM.y-pivot.x*(1.-cos(a));
  }
  VERTEX.y+=lift*(1.-smoothstep(.04,pivot.x,VERTEX.y));
 }else{
  float upper=smoothstep(.68,1.64,VERTEX.y);
  float sway=sin(cycle-.48)*INSTANCE_CUSTOM.y;
  VERTEX.x+=upper*.033*sway;
  VERTEX.y+=(.043*sin(cycle)*sin(cycle)-.025)*INSTANCE_CUSTOM.y;
  float swing=stagger?0.:INSTANCE_CUSTOM.w-.5;
  VERTEX.z+=.37*swing*max(0.,VERTEX.y-.6);
  VERTEX.y-=.064*abs(swing)*upper;
  VERTEX.x+=.105*swing*upper;
 }
 if(stagger){
  float angle=-4.-INSTANCE_CUSTOM.w;
  float weight=abs(INSTANCE_CUSTOM.z);
  float bend=weight*smoothstep(.12,1.79,VERTEX.y);
  VERTEX.xz-=vec2(cos(angle),sin(angle))*bend*(rider?.13:.49);
  if(rider){
   // Rotate the coarse silhouette about its rear contact pair.
   float pitch=-.66*weight;
   mat2 rear=mat2(vec2(cos(pitch),sin(pitch)),vec2(-sin(pitch),cos(pitch)));
   vec2 pivot=vec2(0.,-.63);
   VERTEX.yz=pivot+rear*(VERTEX.yz-pivot);
   NORMAL.yz=rear*NORMAL.yz;
  }else{
   // Compress the legs and fold the upper body over the support knee.
   float chest=smoothstep(.91,1.92,VERTEX.y);
   VERTEX.y-=weight*(.38*smoothstep(.03,.92,VERTEX.y)+.24*chest);
   VERTEX.z+=weight*.33*chest;
  }
  flash=INSTANCE_CUSTOM.z>0.?.67:0.;
 }else{
  float flinch=sin(PI*clamp(INSTANCE_CUSTOM.z,0.,1.));
  float bend=flinch*smoothstep(.45,1.85,VERTEX.y);
  VERTEX.z+=.32*bend;
  VERTEX.y-=.14*bend;
  flash=INSTANCE_CUSTOM.z;
 }
 elevation=VERTEX.y;
}
void fragment(){
 float rim=pow(1.-clamp(dot(VIEW,NORMAL),0.,1.),3.);
 float light=smoothstep(.02,1.62,elevation);
 vec3 dye=pow(COLOR.rgb,vec3(.83));
 ALBEDO=dye*mix(vec3(.45,.41,.36),vec3(1.05),light);
 EMISSION=vec3(1.,.52,.18)*flash*(.19+1.35*rim)+light*(dye*.28+rim*vec3(.115,.14,.17));
 ROUGHNESS=.74-.2*light;
}
