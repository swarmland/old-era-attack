shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
#include "res://render/shaders/range.gdshaderinc"
uniform sampler2D deposits : repeat_disable,filter_linear_mipmap;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform sampler2D cliff_diff : repeat_enable,filter_linear_mipmap;
uniform sampler2D cliff_nor_gl : repeat_enable,filter_linear_mipmap;
varying vec3 point;
void vertex(){
 point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 point.y=range_sample(point.xz).r*30.-.16;
 VERTEX.y=point.y;
}
void fragment(){
 vec4 s=range_sample(point.xz);
 vec3 w=pow(abs(range_normal(s)),vec3(4.));
 w/=max(.001,dot(w,vec3(1.)));
 vec3 q=point*.239;
 q.y=-q.y+.32*q.x+.21*q.z;
 float grain=texture(noise_map,q.xy*.35+q.z*.19).r;
 vec3 detail=texture(cliff_diff,q.zy).rgb*w.x+texture(cliff_diff,q.xz).rgb*w.y+texture(cliff_diff,q.xy).rgb*w.z;
 // Resolve the rock detail on each of the three projection planes.
 vec2 nx=texture(cliff_nor_gl,q.zy).rg*2.-1.;
 vec2 ny=texture(cliff_nor_gl,q.xz).rg*2.-1.;
 vec2 nz=texture(cliff_nor_gl,q.xy).rg*2.-1.;
 vec3 perturb=vec3(0.,nx.y,nx.x)*w.x+vec3(ny.x,0.,-ny.y)*w.y+vec3(nz.x,nz.y,0.)*w.z;
 vec3 base=range_normal(s);
 vec3 normal=normalize(base+(perturb-base*dot(base,perturb))*.38);
 float strata=texture(noise_map,vec2(point.x*.018,point.y*.219+point.x*.067+point.z*.092+grain*.22)).r;
 vec4 sediment=texture(deposits,range_uv(point.xz));
 float snow=smoothstep(.19,.81,sediment.r+.48*(grain-.5)+.22*(detail.g-.4));
 float shadow=mix(.42,1.09,smoothstep(.05,.78,sediment.g));
 float talus=sediment.b*(1.-smoothstep(2.,10.,point.y));
 vec3 vein=mix(vec3(.81,.885,.95),vec3(1.07,.94,.81),sediment.a);
 vec3 cliff=(.32+detail*1.38)*(.73+.58*strata)*vein;
 cliff*=1.-.24*sediment.b;
 cliff=mix(cliff,vec3(.77,.71,.64)*(.47+grain),talus*.65);
 normal=normalize(mix(normal,base,snow*.76));
 vec3 rock=alpine_face(point,normal,s.a,cliff,grain,CAMERA_POSITION_WORLD,snow,shadow);
 float cloud=texture(noise_map,point.xz*.012+vec2(TIME*.002,.0)).r;
 float mist=smoothstep(.27,.74,cloud)*(1.-smoothstep(1.,14.,abs(point.y-5.-grain*4.)));
 ALBEDO=mix(rock,vec3(.79,.83,.87),mist*.074);
}
