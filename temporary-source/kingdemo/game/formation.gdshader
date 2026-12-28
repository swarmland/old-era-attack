shader_type spatial;
render_mode cull_disabled;
varying float flash;
varying float elevation;
void vertex(){
 float cycle=INSTANCE_CUSTOM.x*TAU;
 float step_angle=sin(cycle)*INSTANCE_CUSTOM.y;
 float leg=UV.x;
 bool rider=UV.y>.5;
 if(abs(leg)>.5){
  float a=-step_angle*sign(leg)*(rider?.49:.54);
  float z=0.;
  if(rider){
   z=abs(leg)>4.?-.628:.628;
   if(z<0.) a=-a;
  }
  vec2 pivot=vec2(rider?1.06:.864,z);
  mat2 bend=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
  VERTEX.yz=pivot+bend*(VERTEX.yz-pivot);
  NORMAL.yz=bend*NORMAL.yz;
  float lift=max(0.,cos(cycle)*sign(leg)*(z<0.?-1.:1.));
  VERTEX.y+=.071*lift*INSTANCE_CUSTOM.y*(1.-smoothstep(.04,pivot.x,VERTEX.y));
 }else{
  float upper=smoothstep(.68,1.64,VERTEX.y);
  float sway=sin(cycle-.48)*INSTANCE_CUSTOM.y;
  VERTEX.x+=upper*.033*sway;
  VERTEX.y+=(.043*sin(cycle)*sin(cycle)-.025)*INSTANCE_CUSTOM.y;
  float swing=INSTANCE_CUSTOM.w-.5;
  VERTEX.z+=.37*swing*max(0.,VERTEX.y-.6);
  VERTEX.y-=.064*abs(swing)*upper;
  VERTEX.x+=.105*swing*upper;
 }
 elevation=VERTEX.y;
 flash=INSTANCE_CUSTOM.z;
}
void fragment(){
 float rim=pow(1.-clamp(dot(VIEW,NORMAL),0.,1.),3.);
 float light=smoothstep(.02,1.62,elevation);
 vec3 dye=pow(COLOR.rgb,vec3(.83));
 ALBEDO=dye*mix(vec3(.45,.41,.36),vec3(1.05),light);
 EMISSION=vec3(.64,.21,.045)*flash+light*(dye*.28+rim*vec3(.115,.14,.17));
 ROUGHNESS=.74-.2*light;
}
