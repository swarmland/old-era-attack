shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D blocks_diff : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform float collapse;
varying vec3 local;
varying vec3 normal;
void vertex(){
 local=VERTEX;
 normal=NORMAL;
 // The centre of the roof folds into the courtyard first.
 float fall=smoothstep(3.,10.,local.y)*collapse;
 VERTEX.xz+=fall*vec2(.19,-.37);
 VERTEX.y-=fall*4.15;
}
void fragment(){
 vec2 uv=vec2(abs(normal.x)>abs(normal.z)?local.z:local.x,local.y);
 if(abs(normal.y)>.85) uv=local.xz;
 float ash=texture(noise_map,uv*.37).r;
 float grit=texture(noise_map,uv*2.7).r;
 vec2 block=floor(vec2(uv.x*1.65,uv.y*3.3));
 float crack=fract(sin(dot(block,vec2(67.19,78.21)))*427.51);
 // The central arch gives way before the turret piers on either side.
 float pier=smoothstep(.67,2.55,abs(local.x)+.28*sin(3.*local.z));
 float intact=2.1+pier*(2.9+1.3*sin(local.x*1.07))+.63*cos(2.9*local.z);
 float edge=intact+1.17*(ash-.5)+.8*crack+12.*(1.-collapse)-local.y;
 if(edge<0.) discard;
 vec3 stone=texture(blocks_diff,uv*.24).rgb;
 float burn=1.-smoothstep(.0,3.1,edge+.77*(grit-.5));
 ALBEDO=mix(COLOR.rgb*.68,stone,.48)*(.79-.71*burn)*(.52+.74*ash);
 ROUGHNESS=.94;
 float hot=texture(noise_map,uv*.115+vec2(.16,.72)).r;
 float coal=smoothstep(.52,.72,ash*.43+hot*.57)*burn*smoothstep(.3,.57,grit);
 coal*=1.-smoothstep(.12,1.57,edge);
 EMISSION=vec3(2.2,.45,.04)*coal*(.83+.17*sin(TIME*5.+local.z));
}
