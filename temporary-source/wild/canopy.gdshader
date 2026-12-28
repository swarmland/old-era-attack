shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D bark_diff : repeat_enable,filter_linear_mipmap;
uniform sampler2D bark_nor_gl : repeat_enable,filter_linear_mipmap;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform sampler2D spray : repeat_disable,filter_linear_mipmap;
varying vec3 point;
varying float height;
void vertex(){
 point=VERTEX;
 height=smoothstep(1.6,6.3,VERTEX.y);
 vec3 root=MODEL_MATRIX[3].xyz;
 float gust=.6+.55*sin(TIME*.79+root.x*.23-root.z*.17);
 float wind=TIME*1.35+root.x*.42+root.z*.17;
 float flutter=max(UV.y,0.)*.041*gust*sin(wind*3.6+VERTEX.z*3.);
 VERTEX.x+=height*gust*(sin(wind)*.099+sin(2.3*wind+VERTEX.z)*.04)+flutter;
 VERTEX.z+=height*cos(wind*1.3+VERTEX.x)*.06;
}
void fragment(){
 vec3 c=COLOR.rgb;
 if(UV.x>=0.){
  vec2 leaf=texture(spray,UV,-.48).rg;
  if(leaf.r<.41) discard;
  float value=leaf.g/max(leaf.r,.01);
  if(!FRONT_FACING) NORMAL=-NORMAL;
  float openness=smoothstep(.25,2.4,length(point.xz)*.85+height*.83);
  vec3 pigment=mix(c,vec3(dot(c,vec3(.28,.62,.1))),.21)*(.46+.83*value)*(.69+.39*openness);
  float veins=texture(noise_map,point.xz*.94+point.y*.29).r;
  ALBEDO=pigment*(.85+.29*veins);
  float glow=max(0.,dot(mat3(INV_VIEW_MATRIX)*(-VIEW),normalize(vec3(-.6,.59,.54))));
  EMISSION=pigment*(.045+pow(glow,4.)*.38)*openness;
 }else if(COLOR.a>.86 && COLOR.a<.94){ ALBEDO=c; EMISSION=c*.82;
 }else if(max(c.b,c.r)>c.g*1.65 || c.b>c.r*1.36){ ALBEDO=c;
 }else{
  vec3 axis=abs(mat3(INV_VIEW_MATRIX)*NORMAL);
  vec2 uv=vec2(axis.x>axis.z?point.z:point.x,-point.y)*vec2(.72,.41);
  vec3 wood=texture(bark_diff,uv).rgb;
  vec2 bump=texture(bark_nor_gl,uv).rg*2.-1.;
  vec3 up=mat3(VIEW_MATRIX)*vec3(0.,1.,0.);
  NORMAL=normalize(NORMAL+.54*(bump.x*cross(up,NORMAL)+bump.y*up));
  float moss=texture(noise_map,point.xz*.91+point.y*.42).r;
  float base=1.-smoothstep(.06,.96,point.y+.87*(moss-.5));
  ALBEDO=mix(wood*.69+c*.34,wood*vec3(.52,.76,.28),base*smoothstep(.32,.6,moss))*(1.-base*.42);
 }
 ROUGHNESS=.95;
 SPECULAR=.09;
}
