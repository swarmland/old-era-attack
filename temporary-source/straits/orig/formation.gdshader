shader_type spatial;
render_mode cull_disabled;
varying float flash;
varying float elevation;
void vertex(){
 float step_angle=sin(INSTANCE_CUSTOM.x*TAU)*INSTANCE_CUSTOM.y;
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
  VERTEX.yz=pivot+mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*(VERTEX.yz-pivot);
 }else{
  VERTEX.y+=(.043*sin(INSTANCE_CUSTOM.x*TAU)*sin(INSTANCE_CUSTOM.x*TAU)-.025)*INSTANCE_CUSTOM.y;
  VERTEX.z+=.11*smoothstep(.89,1.,INSTANCE_CUSTOM.w)*max(0.,VERTEX.y-.6);
 }
 elevation=VERTEX.y;
 flash=INSTANCE_CUSTOM.z;
}
void fragment(){
 float rim=pow(1.-clamp(dot(VIEW,NORMAL),0.,1.),3.);
 float light=smoothstep(.02,1.62,elevation);
 vec3 dye=mix(COLOR.rgb,vec3(dot(COLOR.rgb,vec3(.25,.62,.13))),.22);
 ALBEDO=dye*mix(vec3(.45,.41,.36),vec3(.88),light);
 EMISSION=vec3(.64,.21,.045)*flash+light*(dye*.16+rim*vec3(.115,.14,.17));
 ROUGHNESS=.74-.2*light;
}
