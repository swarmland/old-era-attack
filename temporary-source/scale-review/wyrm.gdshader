shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform sampler2D scutes : repeat_enable,filter_linear_mipmap;
uniform float breath=0.;
uniform float fury=0.;
uniform float impact=0.;
varying vec3 local;
varying vec3 axis;
void vertex(){
 local=VERTEX;
 axis=NORMAL;
 float tail=smoothstep(2.85,5.9,-local.z);
 VERTEX.x+=tail*sin(TIME*1.47+local.z*.87)*.47;
 float wing=smoothstep(2.23,7.9,abs(local.x));
 VERTEX.z+=wing*(.38*sin(TIME*2.1+abs(local.x)*.85)+.17*cos(local.y*1.5+TIME));
 VERTEX.y+=wing*.36*sin(TIME*1.66+local.x*.11+local.z);
}
void fragment(){
 vec3 c=COLOR.rgb;
 vec3 n=normalize(NORMAL);
 float type=round(COLOR.a*10.);
 vec3 p=local;
 vec3 w=abs(axis);
 vec2 uv=(w.x>w.z?p.zy:p.xy);
 if(w.y>max(w.x,w.z)) uv=p.xz;
 vec2 flow=vec2(p.x+.48*p.z,p.y-.34*p.z);
 float grain=texture(noise_map,flow*.39).r;
 vec3 weights=w*w*w*w;
 weights/=max(.001,dot(weights,vec3(1.)));
 float mottling=texture(noise_map,flow*.147).r;
 float dust=texture(noise_map,uv*4.7).r;
 float h=.0021*dust+.005*grain;
 vec3 glow=vec3(0.);
 float polish=.56;
 float rim=pow(1.-clamp(dot(VIEW,n),0.,1.),2.4);
 c*=.85+.32*grain+.14*(dust-.5);
 if(type==1.){
  vec2 q=vec2(abs(p.x)-3.94,5.98-p.y);
  vec2 stretch=vec2(atan(q.x,q.y+.001),length(q));
  float sinew=texture(noise_map,stretch*vec2(1.6,.14)+grain*.045).r;
  float vein=texture(noise_map,stretch*vec2(.43,.12)+.021*grain).r;
  float channels=1.-smoothstep(.006,.048,abs(vein-.49+.11*(sinew-.5)));
  float fibers=sin(213.*stretch.x+9.*sinew+4.*grain);
  channels*=.29+.58*grain;
  c*=vec3(1.,.89,.83)*(.58+.65*mottling+.036*fibers)*(1.-.21*channels);
  float thin=smoothstep(.11,2.9,stretch.y);
  c*=mix(vec3(.33,.46,.6),vec3(1.,.88,.67),thin)*(.67+.47*sinew);
  float back=clamp(dot(-VIEW,mat3(VIEW_MATRIX)*vec3(-.67,.49,.56)),0.,1.);
  glow=vec3(.94,.18,.048)*thin*(.073+.32*back+.2*fury)*(1.-.38*channels)*smoothstep(.29,.64,c.r);
  h+=.002*sinew+.00065*channels;
  polish=.72;
 }else if(type==2.){
  float grainline=sin(dot(p,vec3(16.,19.,21.))+grain*6.);
  c*=.72+.18*grain+.081*grainline;
  h+=.002*grainline;
  polish=.41;
 }else if(type==3.){
  if(c.g>.4){
   glow=vec3(1.,.215,.009)*1.36;
  }else{
   float throat=1.-smoothstep(2.64,3.77,p.z);
   c*=vec3(.57,.72,.81)*(.63+.51*grain);
   glow=vec3(1.,.215,.009)*(.056+breath*1.94)*(.26+.91*throat);
  }
  polish=.22;
 }else if(type==4.){
  c*=.53;
  polish=.3;
 }else{
  // Project the relief in bind space so it follows moving joints.
  vec3 q=p*vec3(.31,.36,.31)+.018*grain;
  vec3 scale_map=weights.x*texture(scutes,q.zy).rgb
                +weights.y*texture(scutes,q.xz).rgb
                +weights.z*texture(scutes,q.xy).rgb;
  float relief=scale_map.r-.46;
  float width=mix(.96,.484,smoothstep(1.56,3.6,p.y));
  float breast=(1.-smoothstep(.39,1.12,abs(p.x)/width+.3*(grain-.5)))*smoothstep(1.12,1.74,p.z);
  breast*=smoothstep(.5,1.51,p.y)*(1.-smoothstep(3.62,4.16,p.y))*float(type==5.);
  float band=p.y*4.6-1.09*abs(p.x)+.38*grain+.09*dust;
  float fold=smoothstep(.04,.44,fract(band))*(1.-smoothstep(.68,1.,fract(band)));
  c=mix(c,vec3(.68,.36,.18)*(.64+.4*fold),breast);
  c*=vec3(.93,.95,.93)*(.24+.26*scale_map.g+.27*scale_map.b+.51*grain+.37*mottling);
  h+=.014*relief+.006*mottling+.014*fold*breast;
  float heat=smoothstep(1.76,3.8,p.y)*smoothstep(1.,2.1,p.z);
  float fissure=smoothstep(.57,.77,grain*.71+.41*dust);
  glow+=vec3(1.,.177,.009)*(breath*heat*.38+fury*.24+.037)*fissure;
  glow+=vec3(1.,.23,.046)*breast*(.16+.92*breath)*(1.-.82*fold);
  polish=.47-.36*relief+.19*(grain-.53);
 }
 vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
 vec3 a=cross(dy,n),b=cross(n,dx);
 float det=dot(dx,a);
 vec3 gradient=(a*dFdx(h)+b*dFdy(h))*sign(det)/max(.000001,abs(det));
 NORMAL=normalize(n-gradient/(1.+1.76*length(gradient)));
 ALBEDO=c*mix(.48,1.,smoothstep(.06,2.2,p.y));
 ROUGHNESS=polish;
 SPECULAR=.36;
 EMISSION=glow+rim*(c*.31+vec3(.082,.092,.106))+impact*impact*vec3(.29,.095,.032);
}
