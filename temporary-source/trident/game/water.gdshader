shader_type spatial;
#include "res://sky_light.gdshaderinc"
#include "res://swell.gdshaderinc"
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform sampler2D watershed : filter_linear_mipmap,repeat_disable;
uniform vec2 map_extent;
uniform bool chop=true;
varying vec2 point;
void vertex(){point=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
 vec2 p=point;
 vec4 habitat=texture(watershed,p/map_extent+.5);
 float depth=max(0.,(.5-habitat.r)*36.);
 vec3 bands;
 vec2 caustics;
 vec3 up=ocean_normal(noise_map,p,TIME,chop,length(fwidth(p)),bands,caustics);
 float swell=bands.x;
 float eddy=bands.y;
 float detail=bands.z;
 NORMAL=mat3(VIEW_MATRIX)*up;
 vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
 float mu=clamp(dot(NORMAL,VIEW),0.,1.);
 float fresnel=.072+.85*pow(1.-mu,4.);
 // A static submerged shelf under the moving wave field. The sand
 // edge is broken by outcrops that stay still as the water passes.
 float floor_noise=texture(noise_map,p*.013).r;
 float d=depth+2.4*(floor_noise-.5)+1.25*(swell-.5)+.31*(eddy-.5)+2.*(habitat.a-.5);
 float shoal=1.-smoothstep(1.,16.,d);
 vec3 body=mix(vec3(.044,.174,.226),vec3(.10,.41,.407),shoal);
 body=mix(body,vec3(.41,.51,.385),.76*(1.-smoothstep(.6,5.4,d)));
 body*=.9+.61*(swell-.5)+.22*(eddy-.5)+.38*(floor_noise-.5);
 // Arcs of white water break in shallow water and disperse seaward.
 float breaker=.5+.5*sin(2.62*d+TIME*1.69+detail*2.2);
 float lace=smoothstep(.33,.69,detail*.54+eddy*.46);
 float foam=(.14+.84*lace)*(1.-smoothstep(1.09,2.93,d));
 float comb=smoothstep(.64,.94,breaker)*smoothstep(.25,.68,lace);
 float surf=smoothstep(.24,.76,.62*floor_noise+.38*eddy);
 foam+=comb*(.39+.58*surf)*(1.-smoothstep(1.4,6.8,d));
 foam*=.54+.46*surf;
 if(chop){
  // Refraction shifts the bed under ripples while the intertidal
  // rocks stay anchored to the same coastline as the beach shader.
  vec2 bed=p+up.xz*min(3.,depth)*.52;
  float pebble=texture(noise_map,bed*.37).r;
  float reef=smoothstep(.41,.68,pebble*.63+floor_noise*.37);
  float shelf=mu*(1.-smoothstep(.5,6.7,depth));
  vec3 sand=mix(vec3(.65,.573,.406),vec3(.139,.23,.181),reef);
  body=mix(body,sand*(.76+.42*pebble),.69*shelf);
  float wash=depth+.45*(pebble-.5)+.26*sin(TIME*1.69+detail*2.2);
  foam+=.58*(1.-smoothstep(.025,.31,abs(wash-.36)))*(.28+.72*lace);
  float focus=mix(caustics.x,caustics.y,smoothstep(1.,6.,d));
  float clarity=mu*mu*(1.-smoothstep(3.,10.,d));
  body*=1.+clamp(1.63*(focus-.39),-.27,.91)*clarity;
  body+=vec3(.13,.17,.125)*smoothstep(.47,.81,focus)*clarity;
  float crests=abs(.5-swell);
  foam+=.38*smoothstep(.206,.39,crests)*smoothstep(.5,.78,detail);
  body+=vec3(.067,.098,.092)*smoothstep(.5,.81,eddy)*shoal;
 }
 foam=clamp(foam,0.,1.);
 vec3 sun=normalize(vec3(-.67,.485,.562));
 vec3 glint=vec3(1.,.86,.61)*pow(max(dot(ray,sun),0.),360.)*2.4;
 ALBEDO=mix(body*(1.-fresnel),vec3(.79,.86,.82),foam);
 EMISSION=(sky_light(ray,1.4)*fresnel+glint)*(1.-foam)+body*.08;
 ROUGHNESS=mix(.21,.78,foam);
 SPECULAR=.38;
}
