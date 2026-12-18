shader_type spatial;
#include "res://render/shaders/sky_light.gdshaderinc"
#include "res://render/shaders/swell.gdshaderinc"
#include "res://render/shaders/water_light.gdshaderinc"
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform sampler2D watershed : filter_linear_mipmap,repeat_disable;
uniform sampler2D seabed : repeat_enable,filter_linear_mipmap_anisotropic;
uniform vec2 map_extent;
uniform bool chop=true;
varying vec2 point;
void vertex(){point=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
 vec2 p=point;
 float footprint=length(fwidth(p));
 vec4 habitat=texture(watershed,p/map_extent+.5);
 float offshore=max(0.,(.5-habitat.r)*36.);
 vec3 bands;
 vec2 caustics;
 vec3 up=ocean_normal(noise_map,p,TIME,chop,footprint,bands,caustics);
 NORMAL=mat3(VIEW_MATRIX)*up;
 vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
 float mu=clamp(dot(NORMAL,VIEW),0.,1.);
 float fresnel=water_reflectance(mu);

 // Coast distance is not water depth. Keep the submerged banks fixed
 // while refraction displaces only the view of the bottom.
 float floor_noise=texture(noise_map,p*.013).r;
 float shelf=offshore+2.5*(floor_noise-.5)+2.*(habitat.a-.5);
 float sandbar=texture(noise_map,p*vec2(.0038,.0061)).r-.5;
 float depth=.12+max(0.,shelf-1.)*(.167+.019*offshore)*(.99+.94*sandbar);
 float sunlit=smoothstep(.21,.62,texture(noise_map,p*.009+TIME*vec2(.003,.001)).r);
 float shoal=1.-smoothstep(.5,5.6,depth);
 vec3 body=mix(vec3(.027,.139,.205),vec3(.044,.412,.425),shoal);
 body*=.91+.36*(bands.x-.5)+.21*(bands.y-.5)+.15*sunlit;
 float clarity=1.-smoothstep(1.2,3.6,depth);
 if(chop){
  vec2 bed=p+up.xz*min(2.1,depth)*.85;
  float pebble=texture(noise_map,bed*.37).r;
  float reef=smoothstep(.41,.68,pebble*.63+floor_noise*.37);
  vec3 sand=texture(seabed,bed*.32).rgb*vec3(1.32,1.23,.99);
  sand=mix(sand,sand*vec3(.31,.52,.51),reef);
  float focus=mix(caustics.x,caustics.y,smoothstep(.54,1.51,depth));
  sand*=1.+clamp(2.72*(focus-.39),-.38,1.23)*sunlit;
  // The refracted path through the water is longer at grazing angles.
  float path=depth*inversesqrt(.4375+.5625*mu*mu);
  vec3 transmission=exp(-path*vec3(1.38,.74,.58));
  body=mix(body,sand,transmission*clarity);
  body+=vec3(.057,.102,.096)*smoothstep(.5,.81,bands.y)*shoal;
 }else{
  body=mix(body,vec3(.45,.53,.393),.76*clarity*exp(-depth));
 }

 // Advect the broken wave front toward the dry edge. The backwash
 // leaves a wider, perforated veil on its seaward side.
 float phase=offshore*1.72+TIME*1.83+2.9*(floor_noise-.5)+1.13*(bands.y-.5);
 float aa=clamp(footprint*.38,.016,.24);
 float crest=.5+.5*cos(phase);
 float front=smoothstep(.84-aa,1.,crest);
 float wash=smoothstep(.13,.92,crest)*smoothstep(-.32,.41,sin(phase));
 float broken=smoothstep(.29,.68,.48*bands.y+.52*bands.z);
 float surf=1.-smoothstep(2.6,7.3,offshore+1.7*(floor_noise-.5));
 float foam=surf*(front*(.17+.69*broken)+wash*broken*.44);
 float line=offshore+.36*sin(TIME*1.83+bands.y*2.3)+.52*(bands.z-.5);
 foam+=(1.-smoothstep(1.34,2.68,line))*(.28+.71*broken);
 if(chop){
  float bubbles=texture(noise_map,p*.93+up.xz*.14+vec2(.015,.064)*TIME).r;
  float holes=smoothstep(.26,.57,.65*bubbles+.35*bands.z);
  foam*=.32+.84*holes;
  foam+=.56*smoothstep(.65,.83,bands.x)*smoothstep(.54,.79,bands.z)*holes;
 }
 foam=clamp(foam,0.,1.);
 vec3 sky=sky_light(ray,1.17+1.66*smoothstep(.03,.57,footprint));
 vec3 glint=water_glint(ray,footprint)*(.39+.61*sunlit);
 ALBEDO=mix(body*(1.-fresnel),vec3(.83,.903,.887),foam);
 EMISSION=(sky*fresnel+glint)*(1.-foam)+body*.095;
 ROUGHNESS=mix(.195,.79,foam);
 SPECULAR=.32;
}
