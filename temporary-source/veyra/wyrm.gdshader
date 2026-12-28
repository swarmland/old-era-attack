shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform float breath=0.;
uniform float fury=0.;
varying vec3 local;
void vertex(){
 local=VERTEX;
 float spine=smoothstep(2.15,4.3,local.y)*smoothstep(.3,1.2,local.z);
 float inhale=.045*sin(TIME*2.42);
 VERTEX.x+=spine*.095*sin(TIME*1.77);
 VERTEX.y+=spine*(inhale-breath*.52);
 VERTEX.z+=spine*(inhale+breath*.27);
 VERTEX.x+=smoothstep(2.1,5.7,-local.z)*sin(TIME*1.65+local.z*.88)*.53;
}
void fragment(){
 vec3 c=COLOR.rgb;
 vec3 n=normalize(NORMAL);
 if(!FRONT_FACING) n=-n;
 vec2 uv=vec2(local.x+local.z*.62,-local.y+.38*local.z);
 float grit=texture(noise_map,uv*1.23).r;
 vec2 st=uv*10.7;
 st.x+=.5*mod(floor(st.y),2.);
 vec2 cell=fract(st)-.5;
 float plate=1.-smoothstep(.33,.55,length(cell*vec2(1.,.82)));
 float mask=1.-smoothstep(.32,1.5,length(fwidth(st)));
 float relief=(plate-.47)*mask;
 vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
 float h=.014*relief+.012*grit;
 vec3 a=cross(dy,n),b=cross(n,dx);
 float det=dot(dx,a);
 NORMAL=normalize(n-(a*dFdx(h)+b*dFdy(h))*sign(det)/max(.000001,abs(det)));
 ALBEDO=c*(.71+.48*grit+.37*relief)*(.66+.34*smoothstep(.1,2.,local.y));
 ROUGHNESS=.52-.17*relief;
 float rim=pow(1.-clamp(dot(VIEW,n),0.,1.),3.);
 float throat=1.-smoothstep(.1,1.18,length((local-vec3(0.,3.78,2.7))*vec3(1.,1.45,.57)));
 EMISSION=vec3(1.,.28,.03)*(throat*breath*1.35+fury*.22*(1.-plate)*mask)+rim*c*.46;
 if(c.r>.9 && c.g>.73) EMISSION=c*1.45;
}
