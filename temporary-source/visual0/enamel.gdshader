shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
varying vec3 local_pos;
void vertex(){
 local_pos=VERTEX;
 if(UV.x>.5){
  float hem=max(0.,1.22-VERTEX.y);
  float wind=TIME*3.4+MODEL_MATRIX[3].x*.7+VERTEX.x*3.;
  VERTEX.z-=hem*(.115+.073*sin(wind)+.023*sin(2.3*wind));
  VERTEX.x+=hem*.057*sin(TIME*2.52+MODEL_MATRIX[3].x*.49);
 }
}
void fragment(){
 vec3 p=local_pos;
 vec3 base=COLOR.rgb;
 float kind=round(COLOR.a*5.);
 bool stone=kind==2. || kind==0.;
 bool wood=kind==3.;
 float metal=float(kind==1. || kind==4.);
 // Object-space grain stays attached as models move and turn.
 vec2 uv=p.xy+vec2(.61,-.73)*p.z;
 if(wood) uv=vec2(p.z*.09,p.x+p.y*.83+sin(p.z*4.)*.018);
 float grain=texture(noise_map,uv*(stone?.42:1.35)).r;
 float pores=texture(noise_map,uv*4.7).r;
 float rough=grain*.72+pores*.28-.5;
 float variation=stone?.68:(wood?.53:.22);
 base*=1.+variation*rough;
 if(UV.x>.5){
  vec2 stitch=(p.xy+vec2(p.y,-p.x))*35.;
  float thread=sin(stitch.x)*sin(stitch.y);
  base*=.96+.14*thread+.15*rough;
 }
 if(kind==2.){
  float row=p.y*2.45+grain*.042;
  float joint=(p.x+p.z)*1.24+.5*mod(floor(row),2.)+pores*.025;
  vec2 edge=abs(fract(vec2(row,joint))-.5);
  float seam=max(edge.x,edge.y);
  float upright=1.-abs((mat3(INV_VIEW_MATRIX)*NORMAL).y);
  base*=1.-.26*upright*smoothstep(.435,.499,seam);
 }else if(kind==0.){
  float strata=sin(p.y*26.+grain*5.+p.x*4.);
  base*=.95+.085*strata;
 }
 float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 float lamp=step(.99,COLOR.r)*step(.88,COLOR.g)*step(.46,COLOR.b)*step(COLOR.b,.56);
 ALBEDO=base*mix(.71,1.,smoothstep(0.,.68,p.y));
 ROUGHNESS=clamp(mix(.83,.34,metal)+rough*.28,.24,1.);
 SPECULAR=.22+metal*.47;
 METALLIC=.28*metal;
 // Sky and warm ground reflected in polished trim.
 vec3 r=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
 vec3 light=mix(vec3(.32,.19,.11),vec3(.87,.95,1.),smoothstep(-.18,.3,r.y+rough*.18));
 EMISSION=base*metal*light*(.27+.34*rim)+vec3(.86,.91,1.)*rim*.038+lamp*vec3(.36,.19,.055);
}
