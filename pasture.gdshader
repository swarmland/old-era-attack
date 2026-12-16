shader_type spatial;
render_mode cull_disabled;
#include "res://grassland.gdshaderinc"
uniform sampler2D watershed : repeat_disable,filter_linear_mipmap;
uniform sampler2D surface : repeat_disable,filter_nearest;
uniform sampler2D trails : repeat_disable,filter_linear;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform vec2 town;
uniform vec2 center;
uniform float map_cover;
varying vec3 tint;

float mask(vec2 p){
 vec2 uv=p/vec2(textureSize(surface,0))+.5;
 float ground=textureLod(surface,uv,0.).r*255.;
 if(ground<.5 || ground>6.5) return 0.;
 vec2 city=abs(p+town*sign(p.x));
 if(city.x<13.5 && city.y<10.5) return 0.;
 if(city.x<23. && city.y<11. && (city.y<2.5 || abs(city.y-9.)<1.6)) return 0.;
 float trail=4.*(1.-textureLod(trails,uv,0.).r);
 vec2 q=abs(p);
 if(q.x<88.) trail=min(trail,q.y-.76);
 if(q.x<69.) trail=min(trail,abs(q.y-15.*(1.-smoothstep(9.,69.,q.x))));
 float bank=length(vec2(p.x-1.45*sin(p.y*.24),p.y-clamp(p.y,-32.,60.)));
 return smoothstep(1.67,2.64,trail)*smoothstep(2.26,2.87,bank)*smoothstep(11.,15.,length(p-vec2(0.,-46.)));
}

void vertex(){
 vec2 base=MODEL_MATRIX[3].xz;
 vec2 id=round(base/UV2.x);
 float hash=fract(52.982*fract(dot(id,vec2(.06711056,.00583715))));
 float angle=TAU*hash;
 mat2 rot=mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)));
 // A quarter turn preserves square coverage. Rotate leaves freely.
 float turn=floor(hash*4.)*PI*.5;
 vec2 axis=vec2(cos(turn),sin(turn));
 vec2 offset=mat2(axis,vec2(-axis.y,axis.x))*UV;
 vec2 p=base+offset;
 float radius=length(center-p);
 float close=(1.-smoothstep(9.,18.5,radius))*(1.-smoothstep(15.,21.,CAMERA_POSITION_WORLD.y));
 float falloff=close;
 if(UV2.y>.5){
  float fill=mix(1.-smoothstep(.24,.95,close),map_cover,PROJECTION_MATRIX[3][3]);
  falloff=fill*(1.-smoothstep(30.,48.,radius));
 }
 float cover=falloff<=0.?0.:mask(p)*falloff;
 if(cover<=.001){
  VERTEX=vec3(0.,-.05,0.);
  tint=vec3(0.);
 }else{
  vec2 uv=p/vec2(textureSize(surface,0))+.5;
  float moisture=textureLod(watershed,uv,0.).a;
  float patch_noise=textureLod(noise_map,p*.045,1.).r;
  float grain=textureLod(noise_map,p*.34,2.).r;
  vec3 stand=grassland(moisture,patch_noise,grain);
  float seed=1.-step(.75,COLOR.a);
  float head=1.-step(.25,COLOR.a);
  float height=cover*(1.-.32*map_cover)*(.49+.92*stand.z+.32*stand.x+.29*stand.y);
  height*=mix(1.,smoothstep(.12,.74,stand.y+.28*stand.z),seed);
  float tip=COLOR.b;
  float light_tip=mix(tip,.47+.53*tip,UV2.y);
  float gust=textureLod(noise_map,wind_uv(p,TIME),1.).r;
  float wind=2.4*(gust-.5)+.61*sin(dot(p,vec2(.62,.41))-TIME*1.93)+.42*sin(dot(p,vec2(1.54,-.61))-TIME*2.47);
  float width=mix(1.+.44*stand.x-.21*stand.y,1.,seed);
  VERTEX.xz=offset+rot*VERTEX.xz*width*min(1.,height*2.7);
  VERTEX.xz+=vec2(.049,.029)*(wind+.54)*tip*tip*height;
  VERTEX.y=VERTEX.y*height-.008;
  vec3 leaf=mix(vec3(.386,.481,.174),vec3(.283,.423,.194),stand.x);
  float dry=smoothstep(.14,1.,stand.y*.86+.45*COLOR.g);
  leaf=mix(leaf,vec3(.69,.612,.328),dry);
  leaf=mix(leaf,vec3(.96,.806,.466),head*.85);
  float back=max(0.,dot(normalize(CAMERA_POSITION_WORLD-vec3(p.x,.2,p.y)),vec3(.67,-.49,-.56)));
  tint=leaf*(.68+.51*COLOR.r)*mix(vec3(.44,.48,.35),vec3(1.23,1.17,1.03),light_tip);
  tint+=vec3(.075,.066,.032)*tip*smoothstep(.52,.78,gust);
  tint+=vec3(.18,.129,.038)*back*back*tip;
 }
}
void fragment(){
 vec3 up=mat3(VIEW_MATRIX)*vec3(0.,1.,0.);
 vec3 face=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
 NORMAL=normalize(up+face*.37);
 ALBEDO=tint;
 EMISSION=tint*.16;
 ROUGHNESS=.83;
 SPECULAR=.12;
}
