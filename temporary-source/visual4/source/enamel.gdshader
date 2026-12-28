shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
varying vec3 local_pos;
void vertex(){
 local_pos=VERTEX;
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
 bool stone=kind==2. || kind==0.;
 bool wood=kind==3.;
 float metal=float(kind==1. || kind==4.);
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
 if(UV.x>.5){
  vec2 stitch=(p.xy+vec2(p.y,-p.x))*110.;
  float thread=sin(stitch.x)*sin(stitch.y);
  base*=.84+.09*thread+.27*rough;
  // Diamond and sunburst worked into the folds, not floating geometry.
  vec2 center=vec2(p.x,(p.y-.99)*.79);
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
 if(kind==2.){
  vec2 wall=vec2((p.x+p.z)*1.64,p.y*3.3)+vec2(grain,pores)*.065;
  wall.x+=.5*mod(floor(wall.y),2.);
  vec2 d=abs(fract(wall)-.5);
  float seam=length(max(d-.4,vec2(0.)))+.4;
  float upright=1.-abs(world_n.y);
  float block=texture(noise_map,floor(wall)*.146).r;
  float gap=smoothstep(.416,.497,seam)*upright;
  base*=.78+.39*block-.34*gap;
  height+=.018*block-.024*gap;
 }else if(kind==0.){
  float strata=sin(p.y*26.+grain*5.+p.x*4.);
  base*=.91+.08*strata;
  height+=strata*.004;
  float weather=smoothstep(.39,.64,grain*.71+pores*.29-.11*p.y);
  base=mix(base,vec3(.27,.292,.155),weather*.38);
  if(pool){
   vec2 q=p.xz;
   float ripples=texture(noise_map,q*.39+vec2(.07,.09)*TIME).r;
   float wave=sin(length(q)*18.+ripples*4.-TIME*2.);
   height=.061*ripples+.006*wave;
   base=mix(vec3(.081,.268,.295),vec3(.266,.53,.51),smoothstep(.8,1.77,length(q)+ripples*.32));
  }
 }
 NORMAL=relief(VERTEX,NORMAL,height);
 float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 float lamp=step(.99,COLOR.r)*step(.88,COLOR.g)*step(.46,COLOR.b)*step(COLOR.b,.56);
 ALBEDO=base*mix(.58,1.,smoothstep(0.,.78,p.y));
 ROUGHNESS=clamp(mix(.84,.36,metal)+rough*.31,.23,1.);
 SPECULAR=.16+metal*.45;
 METALLIC=.53*metal;
 vec3 r=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
 vec3 light=mix(vec3(.17,.13,.09),vec3(.86,.93,1.),smoothstep(-.12,.28,r.y+rough*.18));
 EMISSION=base*metal*light*(.29+.36*rim)+vec3(.86,.91,1.)*rim*.013+lamp*vec3(.5,.28,.092);
 if(pool){
  ROUGHNESS=.23;
  SPECULAR=.52;
  EMISSION=light*(.12+.57*rim);
 }
 if(COLOR.r>.97 && COLOR.g>.68 && COLOR.g<.76 && COLOR.b<.37) EMISSION+=vec3(.52,.255,.064);
}
