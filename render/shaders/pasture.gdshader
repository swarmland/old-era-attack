shader_type spatial;
render_mode cull_disabled;
#include "res://render/shaders/grassland.gdshaderinc"
#include "res://render/shaders/tracks.gdshaderinc"
uniform sampler2D watershed : repeat_disable,filter_linear_mipmap;
uniform sampler2D surface : repeat_disable,filter_nearest;
uniform sampler2D trails : repeat_disable,filter_linear;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform vec2 town;
uniform vec2 center;
uniform float map_cover;
uniform bool trample;
uniform vec4 footpath;
#include "res://render/shaders/fragment_motion.gdshaderinc"
uniform int burn_count;
uniform vec4 burns[4];
uniform sampler2D ledge : repeat_disable,filter_linear;
uniform bool has_ledges=false;
uniform vec4 summits;
uniform int summit_count;
uniform float height;
uniform float radius;
#include "res://render/shaders/summit_profile.gdshaderinc"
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
 float distance_to_center=length(center-p);
 float close=(1.-smoothstep(9.,18.5,distance_to_center))*(1.-smoothstep(15.,21.,CAMERA_POSITION_WORLD.y));
 float falloff=close;
 if(UV2.y>.5){
  float fill=mix(1.-smoothstep(.24,.95,close),map_cover,PROJECTION_MATRIX[3][3]);
  falloff=fill*(1.-smoothstep(30.,48.,distance_to_center));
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
  // Vary heights across tussocks and interrupt even rows in grazed patches.
  float tuft=textureLod(noise_map,p*.17+vec2(.37,.25),1.).r;
  float patch_height=mix(.38,1.29,smoothstep(.23,.7,tuft+.19*(grain-.5)));
  float blade_height=patch_height*cover*(1.-.32*map_cover)*(.49+.92*stand.z+.32*stand.x+.29*stand.y);
  blade_height*=mix(1.,smoothstep(.12,.74,stand.y+.28*stand.z),seed);
  float tip=COLOR.b;
  float light_tip=mix(tip,.47+.53*tip,UV2.y);
  float gust=textureLod(noise_map,wind_uv(p,TIME),1.).r;
  float wind=2.4*(gust-.5)+.61*sin(dot(p,vec2(.62,.41))-TIME*1.93)+.42*sin(dot(p,vec2(1.54,-.61))-TIME*2.47);
  float width=mix(1.+.44*stand.x-.21*stand.y,1.,seed);
  VERTEX.xz=offset+rot*VERTEX.xz*width*min(1.,blade_height*2.7);
  VERTEX.xz+=vec2(.049,.029)*(wind+.54)*tip*tip*blade_height;
  VERTEX.y=VERTEX.y*blade_height-.008;
  if(trample && UV2.y<.5 && distance(p,footpath.xy)<5.){
   vec2 trail=footpath.zw-footpath.xy;
   float along=clamp(dot(p-footpath.xy,trail)/max(.001,dot(trail,trail)),0.,1.);
   vec2 away=p-footpath.xy-along*trail;
   float bend=(1.-smoothstep(.19,.87,length(away)))*(1.-.61*along*smoothstep(.0,.65,length(trail)));
   VERTEX.xz+=bend*tip*blade_height*(away*.48+.07*trail);
   VERTEX.y*=1.-.73*bend;
  }
  float pressed=pressure_at(p);
  VERTEX.y*=1.-.94*pressed;
  VERTEX.xz+=vec2(.094,.051)*tip*pressed;
  float charred=0.;
  for(int i=0;i<burn_count;i++){
   if(burns[i].w<=0.) continue;
   vec2 outwards=p-burns[i].xy;
   float d=dot(outwards,outwards)*burns[i].z;
   if(d>2.76) continue;
   float edge=d+.51*(tuft-.5)+.36*(grain-.5);
   float pressure=burns[i].w*(1.-smoothstep(.42,1.47,edge));
   // Wind and blast bend a stem about its root. Bound the reach by the
   // remaining blade length, independent of the radius of the impact.
   float reach=min(.14,VERTEX.y*.65+.014)*pressure;
   VERTEX.xz+=tip*reach*outwards*inversesqrt(max(.01,dot(outwards,outwards)));
   // Leave burnt stubble where the pressure front grazes the sward.
   // Fully bury the central blades to keep them out of the hollow.
   float fringe=smoothstep(.39,.95,edge)*smoothstep(.16,.42,d);
   float stubble=mix(buried_tip(burns[i].z),.059*tip*blade_height*(.43+.57*tuft),fringe);
   VERTEX.y=mix(VERTEX.y,stubble,pressure);
   float singe=burns[i].w*(1.-smoothstep(.69,2.23,edge));
   charred=max(charred,singe);
  }
  if(summit_count>0){
   vec2 d=p-summits.xy;
   if(dot(d,d)>=radius*radius && summit_count>1) d=p-summits.zw;
   if(dot(d,d)<radius*radius){
    float lift=profile(d);
    float shoulder=smoothstep(.37,1.9,lift)*(1.-smoothstep(3.4,5.,lift));
    // Tall clumps share the root mask of the uplifted turf. Leave
    // short stubble on exposed rock instead of an even strip of bare soil.
    float roots=smoothstep(.32,.59,.65*tuft+.35*grain);
    float pocket=smoothstep(.46,.65,tuft*.62+grain*.38);
    // Bend the higher stems out across the bank, varying their reach
    // by clump so grass tips do not form a uniform vertical fringe.
    vec2 outward=d/max(.01,length(d));
    VERTEX.xz+=outward*(.38+.5*COLOR.r)*shoulder*tip*VERTEX.y;
    // Let sheltered tufts stand proud in the gaps between stones.
    // Do not grow full stems through the exposed caps.
    if(has_ledges){
     vec4 bed=textureLod(ledge,d/(2.*radius)+.5,0.);
     float gap=(1.-smoothstep(.08,.21,bed.a))*(1.-smoothstep(.56,.94,bed.r));
     lift+=.46*bed.a*gap;
     shoulder*=1.-.84*gap;
     VERTEX.y*=1.+.47*gap;
    }
    VERTEX.y=lift+VERTEX.y*(1.-shoulder*(.97-.29*roots-.34*pocket));
   }
  }
  vec3 leaf=mix(vec3(.386,.481,.174),vec3(.283,.423,.194),stand.x);
  float dry=smoothstep(.14,1.,stand.y*.86+.45*COLOR.g);
  leaf=mix(leaf,vec3(.69,.612,.328),dry);
  leaf*=mix(vec3(1.13,.99,.85),vec3(.81,.91,.87),tuft);
  leaf=mix(leaf,vec3(.96,.806,.466),head*.85);
  float back=max(0.,dot(normalize(CAMERA_POSITION_WORLD-vec3(p.x,.2,p.y)),vec3(.67,-.49,-.56)));
  tint=leaf*(.68+.51*COLOR.r)*mix(vec3(.44,.48,.35),vec3(1.23,1.17,1.03),light_tip);
  tint+=vec3(.075,.066,.032)*tip*smoothstep(.52,.78,gust);
  tint+=vec3(.18,.129,.038)*back*back*tip;
  tint*=1.-.48*pressed;
  vec3 char_color=mix(vec3(.081,.056,.039),vec3(.38,.294,.167),tip*grain);
  tint=mix(tint,char_color,charred);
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
