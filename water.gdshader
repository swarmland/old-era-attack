shader_type spatial;
#include "res://sky_light.gdshaderinc"
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform sampler2D land : filter_linear,repeat_disable;
uniform bool chop=true;
varying vec2 point;
void vertex(){point=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
 vec2 p=point;
 vec2 coast_uv=p/vec2(textureSize(land,0))+.5;
 float depth=17.*(1.-texture(land,coast_uv).r);
 float swell=texture(noise_map,p*vec2(.027,.059)+vec2(.004,-.019)*TIME).r;
 float eddy=texture(noise_map,p*vec2(.09,.14)+vec2(.006,.031)*TIME).r;
 float detail=eddy;
 vec2 slope=vec2(swell-.5,eddy-.5)*.21;
 if(chop){
  vec2 drift=vec2(p.x+p.y*.51,p.y-p.x*.46);
  detail=texture(noise_map,drift*vec2(.24,.56)+vec2(-.07,.053)*TIME).r;
  float chop2=texture(noise_map,p*vec2(.49,1.18)+vec2(.037,-.115)*TIME).r;
  slope+=vec2(detail-eddy,chop2-swell)*vec2(.147,.192);
 }
 vec3 up=normalize(vec3(slope.x,1.,slope.y));
 NORMAL=mat3(VIEW_MATRIX)*up;
 vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
 float mu=clamp(dot(NORMAL,VIEW),0.,1.);
 float fresnel=.072+.85*pow(1.-mu,4.);
 float d=depth+2.2*(swell-.5)+.94*(eddy-.5);
 float shoal=1.-smoothstep(0.,14.,d);
 vec3 body=mix(vec3(.038,.155,.207),vec3(.128,.391,.382),shoal);
 body=mix(body,vec3(.39,.48,.39),.75*(1.-smoothstep(.6,4.8,d)));
 body*=.76+.37*swell+.18*eddy;
 float breaker=.5+.5*sin(3.4*d+TIME*1.65+detail*3.);
 float lace=smoothstep(.41,.77,detail*.61+eddy*.39);
 float foam=(.32+.68*lace)*(1.-smoothstep(1.04,2.58,d));
 foam+=smoothstep(.83,1.,breaker)*lace*(1.-smoothstep(.7,5.5,d));
 foam=clamp(foam,0.,1.);
 vec3 sun=normalize(vec3(-.67,.485,.562));
 vec3 glint=vec3(1.,.86,.61)*pow(max(dot(ray,sun),0.),360.)*2.4;
 ALBEDO=mix(body*(1.-fresnel),vec3(.79,.86,.82),foam);
 EMISSION=(sky_light(ray,1.4)*fresnel+glint)*(1.-foam)+body*.08;
 ROUGHNESS=mix(.21,.78,foam);
 SPECULAR=.38;
}
