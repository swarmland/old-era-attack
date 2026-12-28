shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform sampler2D spray : repeat_disable,filter_linear_mipmap;
varying vec3 point;
varying float height;
void vertex(){
 point=VERTEX;
 height=smoothstep(1.6,6.3,VERTEX.y);
 vec3 root=MODEL_MATRIX[3].xyz;
 float wind=TIME*1.35+root.x*.42+root.z*.17;
 float flutter=max(UV.y,0.)*.041*sin(wind*3.6+VERTEX.z*3.);
 VERTEX.x+=height*(sin(wind)*.099+sin(2.3*wind+VERTEX.z)*.04)+flutter;
 VERTEX.z+=height*cos(wind*1.3+VERTEX.x)*.06;
}
void fragment(){
 vec3 c=COLOR.rgb;
 if(UV.x>=0.){
  vec2 leaf=texture(spray,UV).rg;
  if(leaf.r<.32) discard;
  float value=leaf.g/max(leaf.r,.01);
  if(!FRONT_FACING) NORMAL=-NORMAL;
  float openness=smoothstep(.25,2.4,length(point.xz)*.85+height*.83);
  vec3 pigment=mix(c,vec3(dot(c,vec3(.28,.62,.1))),.21)*(.46+.83*value)*(.69+.39*openness);
  ALBEDO=pigment;
  float glow=max(0.,dot(mat3(INV_VIEW_MATRIX)*(-VIEW),normalize(vec3(-.6,.59,.54))));
  EMISSION=pigment*(.045+pow(glow,4.)*.38)*openness;
 }else{
  vec2 uv=vec2(point.x+point.z*.78,point.y*.12);
  float grain=texture(noise_map,uv*1.9).r;
  float cracks=texture(noise_map,uv*5.8+grain*.051).r;
  ALBEDO=c*(.36+.74*grain+.39*cracks)*(.54+.46*smoothstep(0.,1.,point.y));
 }
 ROUGHNESS=.95;
 SPECULAR=.09;
}
