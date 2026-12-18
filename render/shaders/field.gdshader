shader_type spatial;
render_mode cull_disabled;
#include "res://render/shaders/tracks.gdshaderinc"
#include "res://render/shaders/fragment_motion.gdshaderinc"
uniform int burn_count;
uniform vec4 burns[4];
uniform sampler2D plots : hint_default_black, repeat_disable, filter_nearest;
uniform bool land_scatter=false;
uniform bool aquatic=false;
uniform bool riverbank=false;
uniform float fade_end=38.;
varying vec3 tint;
void vertex(){
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 vec2 cell=p.xz/vec2(textureSize(plots,0))+.5;
 // Wetland plants share this shader but grow inside the water mask.
 float plot=textureLod(plots,cell,0.).r;
 bool cleared=plot>.99 || plot<.5/255.;
 if(land_scatter && abs(p.x)<4. && p.z> -32. && p.z<60.){
  // Woodland litter can extend several metres past its parent tree.
  cleared=cleared || abs(p.x-1.45*sin(.24*p.z))<2.32;
 }
 if(land_scatter && cleared){
  VERTEX.y=-.21/max(.01,length(MODEL_MATRIX[1].xyz));
  tint=vec3(0.);
 }else{
 float gust=sin(dot(p.xz,vec2(.63,.41))-TIME*1.93);
 float flutter=sin(dot(p.xz,vec2(2.7,-1.26))-TIME*3.74);
 float bend=smoothstep(.04,.53,p.y);
 float sweep=sin(dot(p.xz,vec2(.31,.16))-TIME*1.57);
 float variation=sin(p.x*1.14+p.z*.48)*cos(p.z*1.62-p.x*.22);
 // Sink distant blades into the turf before their cell is culled.
 float fade=(1.-PROJECTION_MATRIX[3][3])*smoothstep(fade_end*.66,fade_end,distance(p,CAMERA_POSITION_WORLD));
 VERTEX.y=mix(VERTEX.y,-.045,fade);
 VERTEX.xz+=vec2(.092,.061)*(gust+.18*flutter+.48*sweep)*bend;
 VERTEX.y-=.022*gust*gust*bend;
 float back=clamp(dot(normalize(CAMERA_POSITION_WORLD-p),vec3(.67,-.49,-.56)),0.,1.);
 tint=COLOR.rgb*(.93+.07*gust)*mix(vec3(.83,.88,.83),vec3(1.17,1.08,.91),bend);
 tint*=mix(vec3(.71,.78,.64),vec3(1.13,1.04,.94),.5+.5*variation);
 tint+=vec3(.115,.074,.023)*back*back*bend;
 // Vertex colours arrive in linear or display space depending on the
 // renderer. Preserve the bounced light on dark stems in both cases.
 float green=smoothstep(.0,.07,COLOR.g-COLOR.b)*smoothstep(-.08,.035,COLOR.g-COLOR.r);
 tint+=green*vec3(.046,.066,.023)*(1.-bend*.52);
 float pressed=pressure_at(p.xz);
 VERTEX.y*=1.-pressed*.91;
 tint*=1.-pressed*.37;
 // Scatter meshes use nonuniform instance scales. Convert the soil
 // depth into blade space so even short tufts sit below the bowl.
 for(int i=0;i<burn_count;i++){
  if(burns[i].w<=0.) continue;
  vec2 delta=p.xz-burns[i].xy;
  float d=dot(delta,delta)*burns[i].z;
  if(d>2.25) continue;
  float singe=burns[i].w*(1.-smoothstep(.38,1.91,d+.27*variation));
  float flatten=burns[i].w*(1.-smoothstep(.24,1.09,d+.13*variation));
  VERTEX.y=mix(VERTEX.y,buried_tip(burns[i].z)/max(.01,length(MODEL_MATRIX[1].xyz)),flatten);
  tint=mix(tint,tint*vec3(.55,.29,.15),singe);
 }
 }
}
void fragment(){
 NORMAL=mat3(VIEW_MATRIX)*vec3(0.,1.,0.);
 ALBEDO=tint;
 EMISSION=tint*.135+vec3(.027,.034,.014)*(1.-smoothstep(.04,.34,tint.g));
 ROUGHNESS=1.;
 if(aquatic){
  if(UV.x>2.5){
   vec3 stone=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
   NORMAL=dot(stone,VIEW)<0.?-stone:stone;
   float height=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).y-.04;
   float dry=smoothstep(.008,.066,height);
   float sheen=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
   ALBEDO=mix(vec3(.178,.166,.142),vec3(.48,.441,.36),COLOR.r)*(.48+.42*dry);
   EMISSION=vec3(.41,.54,.64)*(.038+.31*sheen)*(1.-dry);
   ROUGHNESS=.17+.47*dry;
  }else if(UV.x>1.5){
   // Restore shading on upright reeds. The upward normal used for
   // distant grass had made their back faces as bright as the tips.
   vec3 side=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
   if(dot(side,VIEW)<0.) side=-side;
   NORMAL=normalize(NORMAL+(riverbank?.47:.84)*side);
   ALBEDO*=riverbank?vec3(.91,.96,.89):vec3(.62,.74,.68);
   EMISSION*=riverbank?.93:.73;
  }else{
   // Radial veins split near the rim. Filter both scales away
   // before a leaf becomes too small to resolve in command view.
   float r=length(UV);
   float theta=atan(UV.y,UV.x+.00001);
   float detail=1.-smoothstep(.027,.16,length(fwidth(UV)));
   float rib=cos(theta*12.+.64*sin(r*5.+theta*3.));
   float fork=cos(theta*36.+r*14.);
   float vein=smoothstep(.81,.99,rib)+.46*smoothstep(.83,.99,fork)*r;
   float edge=smoothstep(.88,.99,r);
   ALBEDO*=.84+.19*r+.24*detail*vein;
   ALBEDO+=vec3(.096,.062,.007)*edge;
   EMISSION*=.42;
   NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX*MODEL_MATRIX)*vec3(-UV.x,0.,-UV.y)*(.077+.19*edge));
   ROUGHNESS=.31+.29*edge;
   SPECULAR=.41;
  }
 }
}
