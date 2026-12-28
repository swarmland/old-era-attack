shader_type spatial;
render_mode cull_disabled, diffuse_burley;
#include "res://sky_light.gdshaderinc"
uniform sampler2D cliff_diff : repeat_enable,filter_linear_mipmap;
uniform sampler2D cliff_nor_gl : repeat_enable,filter_linear_mipmap;
uniform sampler2D blocks_diff : repeat_enable,filter_linear_mipmap;
uniform sampler2D blocks_nor_gl : repeat_enable,filter_linear_mipmap;
uniform sampler2D planks_diff : repeat_enable,filter_linear_mipmap;
uniform sampler2D planks_nor_gl : repeat_enable,filter_linear_mipmap;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform vec3 stride_drape = vec3(0.);
varying vec3 local_pos;
varying vec3 axis;
void vertex(){
 // Bind-space eye centre after the portrait proportions in forge.py.
 // Only tagged eye surfaces and the close edges of the lids move.
 bool eye=COLOR.a>.755 && COLOR.a<.789;
 bool skin=COLOR.a>.955 && COLOR.a<.985;
 if(eye || skin){
  vec2 delta=vec2(abs(VERTEX.x)-.0381,VERTEX.y-1.6589);
  float cycle=mod(TIME+MODEL_MATRIX[3].x*.18,4.67);
  float blink=1.-smoothstep(.012,.108,abs(cycle-.54));
  float lid=(1.-smoothstep(.014,.024,abs(delta.y)))*(1.-smoothstep(.016,.029,abs(delta.x)))*smoothstep(.104,.121,VERTEX.z);
  VERTEX.y-=delta.y*blink*(eye?.964:.73*lid);
  VERTEX.z+=blink*(eye?-.009:.01*lid);
 }
 local_pos=VERTEX;
 axis=NORMAL;
 if(UV2.y>.5){
  float gust=TIME*2.34+dot((MODEL_MATRIX*vec4(VERTEX,1.)).xz,vec2(.87,1.53));
  VERTEX.xz+=vec2(.084,.035)*VERTEX.y*VERTEX.y*(sin(gust)+.36*cos(1.75*gust));
 }
 if(UV.y>0.){
  // Robe pleats follow the leg underneath, with the belt pinned in place.
  float side=smoothstep(-.156,.156,VERTEX.x)*2.-1.;
  vec2 step_dir=stride_drape.xy*side;
  float knee=max(0.,stride_drape.z*side);
  float front=smoothstep(-.03,.13,VERTEX.z);
  vec2 extension=vec2(.25,.305)*step_dir;
  extension.y+=front*(.133*knee+.144*length(stride_drape.xy));
  VERTEX.xz+=extension*UV.y;
  VERTEX.y+=UV.y*(.062*knee+.047*length(step_dir));
 }
 if(UV.x>.5){
  float hem=max(0.,1.41-VERTEX.y);
  float wind=TIME*3.4+MODEL_MATRIX[3].x*.7+VERTEX.x*3.;
  VERTEX.z-=hem*(.088+.064*sin(wind)+.021*sin(2.3*wind));
  VERTEX.x+=hem*.046*sin(TIME*2.52+MODEL_MATRIX[3].x*.49);
 }
}
// Resolve a small height field against the actual surface, without requiring UV tangents.
vec3 relief(vec3 pos, vec3 n, float h){
 vec3 x=dFdx(pos), y=dFdy(pos);
 vec3 a=cross(y,n), b=cross(n,x);
 float det=dot(x,a);
 vec3 g=(a*dFdx(h)+b*dFdy(h))*sign(det)/max(.0000004,abs(det));
 return normalize(n-g/(1.+1.4*length(g)));
}
void fragment(){
 vec3 p=local_pos;
 vec3 base=COLOR.rgb;
 float kind=round(COLOR.a*5.);
 bool pool=COLOR.a>.075 && COLOR.a<.125;
 bool bridge=COLOR.a>.425 && COLOR.a<.47;
 bool stone=kind==2. || kind==0.;
 bool roof=COLOR.a>.635 && COLOR.a<.69;
 bool wood=kind==3. && !roof;
 float metal=float(kind==1. || (kind==4. && COLOR.a>.79 && COLOR.a<.821));
 vec3 world_n=mat3(INV_VIEW_MATRIX)*NORMAL;
 vec2 uv=p.xy+vec2(.61,-.73)*p.z;
 if(wood) uv=vec2(p.z*.09+p.y*.13,p.x+p.y*.83+sin(p.z*4.)*.018);
 float grain=texture(noise_map,uv*(stone?.42:1.35)).r;
 float pores=texture(noise_map,uv*4.7).r;
 float rough=grain*.72+pores*.28-.5;
 float height=(stone?.032:(wood?.009:.0018))*rough;
 base=mix(base,vec3(dot(base,vec3(.25,.62,.13))),.22);
 base*=.84+rough*(stone?.79:(wood?.76:.37));
 if(kind==1.) base=mix(base,vec3(.57,.388,.165),.43);
 if(kind==5. && COLOR.a>.985){
  // Velvet nap and woven threads soften at distance to avoid moire.
  vec2 weave=uv*205.;
  float mask=1.-smoothstep(.43,2.45,length(fwidth(weave)));
  float yarn=cos(weave.x)*sin(weave.y);
  base*=.92+.081*yarn*mask+.22*rough;
  height+=.00051*mask*yarn;
  float dirt=1.-smoothstep(.09,.54,p.y+.18*rough);
  base=mix(base,vec3(.21,.147,.088)*(.72+pores),dirt*.46);
  vec2 twill=(uv+vec2(uv.y,-uv.x))*66.;
  float fold=sin(twill.x+.7*sin(twill.y*.51));
  height+=.00091*fold*mask;
  base*=1.+.064*fold*mask;
 }
 if(UV.x>.5){
  vec2 stitch=(p.xy+vec2(p.y,-p.x))*110.;
  float thread=sin(stitch.x)*sin(stitch.y);
  base*=1.12+.09*thread+.27*rough;
  // Diamond and sunburst worked into the folds, not floating geometry.
  vec2 center=vec2(p.x,(p.y-1.025)*.81)*1.48;
  float radius=length(center);
  float angle=atan(center.y,center.x);
  float gem=abs(center.x)+abs(center.y);
  float ray=abs(sin(8.*angle));
  float edge=min(abs(gem-.123),abs(gem-.099));
  float pattern=min(edge,abs(radius-.148));
  pattern=min(pattern,abs(radius-.18+.022*ray));
  float gilding=1.-smoothstep(.002,.005+fwidth(radius)*.45,pattern);
  gilding=max(gilding,1.-smoothstep(.032,.038,gem));
  base=mix(base,vec3(.68,.49,.24)*(1.+rough*.5),gilding);
  metal=max(metal,.6*gilding);
  height+=.001*gilding;
 }
 // Dominant-axis projection follows the model as it turns. Preserve the
 // orientation of the stone courses around both sides of a corner.
 vec3 n=abs(axis);
 vec2 map_uv=n.y>max(n.x,n.z)?p.xz:(n.x>n.z?p.zy:p.xy);
 map_uv*=vec2(1.,-1.);
 vec2 bump=vec2(0.);
 if(kind==2.){
  map_uv*=.31;
  vec3 rock=texture(blocks_diff,map_uv).rgb;
  bump=texture(blocks_nor_gl,map_uv).rg*2.-1.;
  // Rain streaks, darkened mortar and algae collect at footing level.
  float stain=texture(noise_map,vec2((p.x+p.z)*.67,p.y*.067)).r;
  float lichen=1.-smoothstep(.05,1.25,p.y+.92*(grain-.48)+.48*(stain-.5));
  base*=.31+1.43*rock;
  if(bridge){
   lichen*=.18*(1.-n.y);
   if(n.y>.8 && p.y<.11) base=mix(base,vec3(.66,.604,.52)*(.55+rock),.57);
  }
  base*=mix(vec3(.68,.719,.55),vec3(1.),1.-lichen);
  base*=.81+.33*stain+.14*(grain-.5);
  height*=.26;
 }else if(kind==0.){
  map_uv*=.41;
  base*=.37+1.55*texture(cliff_diff,map_uv).rgb;
  bump=texture(cliff_nor_gl,map_uv).rg*2.-1.;
  height*=.35;
  float weather=smoothstep(.39,.64,grain*.71+pores*.29-.11*p.y);
  base=mix(base,vec3(.27,.292,.155),weather*.38);
  if(pool){
   bump=vec2(0.);
   vec2 q=p.xz;
   float ripples=texture(noise_map,q*.39+vec2(.07,.09)*TIME).r;
   float wave=sin(length(q)*18.+ripples*4.-TIME*2.);
   height=.061*ripples+.006*wave;
   base=mix(vec3(.09,.35,.37),vec3(.266,.53,.51),smoothstep(.8,1.77,length(q)+ripples*.32));
  }
 }
 if(COLOR.a>.015 && COLOR.a<.045){
  base=vec3(.32,.205,.128)*(.69+1.25*rough+.26*grain);
  height=.038*rough;
 }
 if(roof){
  // Individual staggered slate courses, fading out below a pixel.
  vec2 sl=vec2(n.x>n.z?p.z:p.x,-p.y)*vec2(4.1,4.9);
  if(COLOR.r>.59) sl=vec2(p.z*5.3,abs(p.x)*3.84);
  sl.x+=.5*mod(floor(sl.y),2.);
  vec2 tile=floor(sl);
  vec2 st=fract(sl);
  float variance=fract(52.982*fract(dot(tile,vec2(.06711056,.00583715))));
  float lod=1.-smoothstep(.23,1.04,max(fwidth(sl.x),fwidth(sl.y)));
  float join=smoothstep(.0,.075,min(st.x,1.-st.x))*smoothstep(.0,.13,st.y);
  base*=.89+lod*(.18+.43*(variance-.5)-.52*(1.-join))+.29*(grain-.5);
  height+=lod*(.009*st.y+.006*join);
 }
 if(wood){
  map_uv=map_uv.yx*.44;
  base*=.53+1.75*texture(planks_diff,map_uv).rgb;
  bump=texture(planks_nor_gl,map_uv).rg*2.-1.;
 }
 // Cotangent frame from screen derivatives gives the relief the right
 // orientation even on opposite faces and nonuniformly scaled scenery.
 vec3 du=cross(dFdy(VERTEX),NORMAL);
 vec3 dv=cross(NORMAL,dFdx(VERTEX));
 vec3 t=du*dFdx(map_uv.x)+dv*dFdy(map_uv.x);
 vec3 b=du*dFdx(map_uv.y)+dv*dFdy(map_uv.y);
 float inv=inversesqrt(max(1.e-12,max(dot(t,t),dot(b,b))));
 NORMAL=normalize(relief(VERTEX,NORMAL,height)+(t*bump.x-b*bump.y)*inv*.79);
 // Oxide in recesses and fine, uneven burnishing on exposed trim.
 if(metal>.5 && COLOR.a<.82){
  float wear=texture(noise_map,uv*vec2(9.,1.2)).r;
  float tarnish=smoothstep(.49,.75,pores*.43+wear*.57+UV2.x*.38);
  base*=mix(vec3(1.1,1.07,1.),vec3(.56,.635,.58),tarnish);
  rough+=.46*tarnish+.26*(wear-.5);
 }
 float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 float lamp=step(.99,COLOR.r)*step(.88,COLOR.g)*step(.46,COLOR.b)*step(COLOR.b,.56);
 ALBEDO=base*(bridge?1.:mix(.69,1.,smoothstep(0.,.78,p.y)));
 ROUGHNESS=clamp(mix(.84,.36,metal)+rough*.31,.23,1.);
 SPECULAR=.16+metal*.45;
 METALLIC=.53*metal;
 vec3 r=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
 vec3 light=mix(vec3(.17,.13,.09),vec3(.86,.93,1.),smoothstep(-.12,.28,r.y+rough*.18));
 if(metal>.05 || pool){
  vec3 sky=sky_light(r,3.+rough*1.8);
  light=mix(vec3(.19,.143,.095)+.17*grain,sky,smoothstep(.009,.28,r.y+.103*rough));
 }
 EMISSION=base*metal*light*(.39+.37*rim)+vec3(.86,.91,1.)*rim*.013+lamp*vec3(.5,.28,.092);
 if(pool){
  ROUGHNESS=.23;
  SPECULAR=.52;
  EMISSION=light*(.15+.57*rim)+vec3(.015,.085,.092);
 }
 // Skylight catches raised folds and polished edges even inside a shadow.
 if(kind==5. || metal>.05){
  vec3 facing=mat3(INV_VIEW_MATRIX)*NORMAL;
  float skyward=smoothstep(-.65,.75,facing.y);
  vec3 sheen=mix(vec3(.51,.68,.94),vec3(1.,.82,.53),smoothstep(.08,.94,dot(facing,vec3(-.67,.49,.56))));
  EMISSION+=base*(.08+.19*skyward)+sheen*(.068+.22*skyward)*rim;
 }
 if(bridge){
  // Four fixed lanterns spill onto the flagstones without dynamic lights.
  vec3 delta=abs(p)-vec3(4.34,1.89,2.67);
  float spill=max(0.,1.-dot(delta,delta)*.084);
  EMISSION+=base*vec3(.54,.268,.062)*spill*spill;
 }
 if(COLOR.a>.71 && COLOR.a<.75){
  // Faceted spell crystals retain their school color in shadow.
  ROUGHNESS=.19;
  METALLIC=.12;
  EMISSION=COLOR.rgb*(.46+.41*rim+.13*grain);
 }
 if(COLOR.a>.955 && COLOR.a<.985){
  // Warm light on thin skin. Keep fabric weave off the cheeks.
  float warmth=smoothstep(.32,.69,texture(noise_map,p.xy*4.).r);
  ALBEDO=COLOR.rgb*mix(vec3(.89,.78,.76),vec3(.98,.94,.91),warmth);
  EMISSION=ALBEDO*vec3(.23,.145,.109)+vec3(.083,.026,.016)*rim;
  ROUGHNESS=.64;

 }
 if(COLOR.a>.755 && COLOR.a<.789){
  ALBEDO=COLOR.rgb*.82;
  ROUGHNESS=.27;
  SPECULAR=.54;
  EMISSION=COLOR.rgb*(.09+.38*step(.89,COLOR.r));
 }
 if(COLOR.a>.825 && COLOR.a<.86){
  float strand=texture(noise_map,vec2(23.*(p.x+.44*p.z)+.22*grain,p.y*1.29)).r;
  float fiber=sin(412.*(p.x+.44*p.z)+grain*14.+strand*6.);
  ALBEDO=COLOR.rgb*(.45+.81*strand+.083*fiber);
  METALLIC=0.;
  SPECULAR=.25;
  ROUGHNESS=.71;
  EMISSION=ALBEDO*.115+vec3(.14,.123,.11)*rim;
 }
 if(UV2.y>.5){
  float tip=smoothstep(.0,.88,p.y);
  ALBEDO=base*mix(vec3(.39,.41,.24),vec3(1.05,.94,.78),tip);
  EMISSION=base*tip*.18;
 }
 float cavity=smoothstep(.07,1.,UV2.x);
 ALBEDO*=1.-.47*cavity;
 EMISSION*=1.-.38*cavity;
 if(COLOR.a>.93 && COLOR.a<.96){
  float pane=.9+.1*sin(TIME*2.4+dot(MODEL_MATRIX[3].xz,vec2(.87,.35)))+.21*rough;
  ALBEDO=vec3(.44,.21,.06);
  EMISSION=vec3(1.16,.68,.23)*pane;
 }
 if(COLOR.a>.86 && COLOR.a<.93) EMISSION+=vec3(.87,.45,.08);

}
