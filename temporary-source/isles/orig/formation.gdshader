shader_type spatial;
render_mode cull_disabled;
varying float flash;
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
 flash=INSTANCE_CUSTOM.z;
}
void fragment(){
 ALBEDO=COLOR.rgb;
 EMISSION=vec3(.64,.21,.045)*flash;
 ROUGHNESS=.79;
}
