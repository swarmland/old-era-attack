shader_type spatial;
#include "res://water_light.gdshaderinc"
#include "res://swell.gdshaderinc"
#include "res://grassland.gdshaderinc"
#include "res://sky_light.gdshaderinc"
#include "res://citadel.gdshaderinc"
uniform sampler2D watershed : repeat_disable,filter_linear_mipmap;
uniform sampler2D trails : repeat_disable,filter_linear;
varying vec2 p;
uniform sampler2D sward : repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D turf_diff : repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D turf_nor_gl : repeat_enable,filter_linear_mipmap;
uniform sampler2D soil_diff : repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D soil_nor_gl : repeat_enable,filter_linear_mipmap;
uniform sampler2D pavers_diff : repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D pavers_nor_gl : repeat_enable,filter_linear_mipmap;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
float noise(vec2 uv){return texture(noise_map,uv).r;}
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
 vec2 q=abs(p);
 vec2 atlas=p/vec2(textureSize(trails,0))+.5;
 vec4 basin_map=texture(watershed,atlas);
 float shore_m=(basin_map.r-.5)*36.;
 float trail_dist=4.*(1.-texture(trails,atlas).r);
 float n=noise(p*.045);
 float grain=noise(p*.34);
 float fine=noise(p*1.2);
 float dust=noise(p*3.3);
 float split=noise(p*.54+vec2(.22,.24));
 float edge=(n-.5)*1.7+(grain-.5)*.57;
 float city=length((p-(vec2(86.,0.)-city_offset)*sign(p.x))*vec2(1.,.87))-9.5;
 float dist=min(max(q.y-2.65,q.x-88.),city)+edge;
 // Preserve the physical scale across both camera projections.
 vec2 turf_uv=p*.244;
 vec2 soil_uv=p*.285;
 vec2 street_uv=p*.211+(vec2(n,grain)-.5)*.012;
 vec3 turf=texture(turf_diff,turf_uv).rgb;
 // Blender's 4.8 m patch carries leaf shadows down to the overhead mips.
 vec2 sward_uv=(p+.27*(basin_map.gb-.5))/4.8;
 vec3 tuft=min(texture(sward,sward_uv).rgb*vec3(2.32,2.22,2.47),vec3(.87));
 // Pasture, dry thatch and richer low patches on island scale.
 float wet_soil=smoothstep(.045,.96,basin_map.a+(grain-.5)*.31);
 vec3 stand=grassland(basin_map.a,n,grain);
 // A second, rotated cut of the bake breaks up repeating rosettes.
 vec2 cross_uv=mat2(vec2(.81,.59),vec2(-.59,.81))*sward_uv*1.43;
 vec3 thatch=texture(sward,cross_uv).rgb*vec3(2.57,2.28,2.12);
 vec3 grass=mix(turf,mix(tuft,thatch,.24+.5*stand.y),.59+.23*stand.z);
 vec3 dye=mix(vec3(.70,.825,.65),vec3(.55,.719,.683),stand.x);
 dye=mix(dye,vec3(1.065,.952,.787),stand.y);
 grass*=dye*mix(.86,1.12,stand.z);
 // Ripple highlights survive the loss of individual silhouettes at map scale.
 vec2 breeze=vec2(.83,.55);
 float wave=noise(wind_uv(p,TIME));
 float glint=smoothstep(.52,.78,wave)*stand.z;
 grass+=vec3(.074,.067,.029)*glint;
 grass=mix(grass,texture(soil_diff,soil_uv*1.09).rgb*.78,smoothstep(.55,.79,split*.53+n*.23+stand.y*.24)*.36);
 // Pebbly strands interrupted by small pockets of salt-tolerant grass.
 float spray=1.-smoothstep(.35,3.4,shore_m+edge*2.6+1.22*(split-.5));
 float strand=spray*(1.-smoothstep(.35,.65,n*.6+.4*grain)*smoothstep(.2,2.2,shore_m));
 vec3 shingle=texture(soil_diff,vec2(p.x-p.y,p.x+p.y)*.37).rgb;
 shingle*=mix(vec3(.74,.69,.615),vec3(1.38,1.245,1.07),smoothstep(-.15,1.35,shore_m+edge));
 grass=mix(grass,shingle,strand);
 vec3 stone=texture(pavers_diff,street_uv).rgb*vec3(1.19,1.1,.97);
 float paving=1.-smoothstep(-.95,.12,min(city+edge,dist+1.35+1.7*(n-.5)));
 vec3 earth=texture(soil_diff,soil_uv).rgb*vec3(1.28,1.12,.97);
 // Flank trails and the river use the world-space coordinates in vale.gd.
 float trail=abs(q.y-15.*(1.-smoothstep(9.,69.,q.x)));
 float fork=(1.-smoothstep(1.28,1.81,trail+edge*.49))*(1.-smoothstep(65.,69.,q.x));
 fork=max(fork,1.-smoothstep(1.58,2.35,trail_dist+edge*.86+.23*(split-.5)));
 trail=min(trail,trail_dist);
 float river=length(vec2(p.x-1.45*sin(p.y*.24),p.y-clamp(p.y,-32.,60.)));
 float shore=river+edge*.26;
 float ruts=trail-.78+.29*(grain-.5)+.38*(n-.5);
 float track=1.-smoothstep(.06,.37,abs(ruts));
 float rut=abs(q.y-1.08+.19*(grain-.5)+.32*(n-.5));
 float wheel=(1.-smoothstep(.054,.279,rut))*(1.-smoothstep(61.,68.,q.x));
 // Ragged encroachment of turf varies with drainage. Preserve the road
 // centre from overhead while breaking up the border in low views.
 float intrusion=(split-.5)*.76+(fine-.5)*.61+(dust-.5)*.23;
 float shoulder=smoothstep(-.62,.57,dist+intrusion);
 float verge_band=4.*shoulder*(1.-shoulder);
 shoulder=mix(shoulder,smoothstep(.26,.69,.5+intrusion),.44*verge_band);
 fork=clamp(fork+fork*(1.-fork)*intrusion*1.86,0.,1.);
 float turf_weight=shoulder*(1.-fork);
 float stone_weight=(1.-shoulder)*paving;
 vec3 soil=earth*(.91+.21*split-.28*track*fork)+.084*(dust-.5);
 vec3 land=grass*turf_weight+stone*stone_weight+soil*(1.-turf_weight-stone_weight);
 land=mix(land,earth*vec3(.64,.615,.56),wheel*(.19+.33*dust));
 land=mix(land,earth*vec3(.83,.89,.88),1.-smoothstep(2.25,3.04,shore));
 float yard_cover;
 land=courtyard(p,land,stone,yard_cover);
 float moss=smoothstep(.39,.71,n*.42+grain*.35+split*.23);
 land=mix(land,grass*.78,moss*fork*(1.-track)*.47);
 float damp_track=track*fork*wet_soil*(1.-yard_cover);
 float churn=smoothstep(.24,.66,.64*grain+.36*split);
 float hollow=smoothstep(.41,.68,.49*n+.36*split+.15*grain);
 float puddle=smoothstep(.29,.56,damp_track*(.16+churn)*hollow);
 land*=1.-.24*puddle;
 land=mix(land,shingle*.86,verge_band*churn*.26*(1.-yard_cover));
 land*=1.-(.05*track+.16*damp_track)*fork;
 // Grass colonises the raised crown between the compressed wheel tracks.
 float crown=(1.-smoothstep(.03,.68,trail+.31*(grain-.5)))*fork;
 land=mix(land,grass*.87,crown*smoothstep(.26,.66,wet_soil*.48+n*.52)*.81*(1.-yard_cover));
 float cloud=noise(p*.009+TIME*vec2(.003,.001));
 land*=mix(vec3(.77,.84,.91),vec3(1.,1.,.97),smoothstep(.21,.62,cloud));
 float basin=1.-smoothstep(9.,15.,length(p-vec2(0.,-46.))+edge*2.);
 // Scorched earth and gravel fans washed down from the cirque.
 float cinder=smoothstep(.29,.72,grain*.57+split*.28+fine*.15);
 vec3 ash=mix(vec3(.54,.432,.33),vec3(.32,.315,.331),cinder);
 vec3 scree=mix(earth,shingle,.42+.29*cinder)*ash;
 land=mix(land,scree+vec3(.146,.069,.021)*smoothstep(.53,.76,grain),basin);
 float wet=1.-smoothstep(2.29,2.46,shore);
 // Map the OpenGL tangent frame to the horizontal game plane.
 vec2 grass_n=texture(turf_nor_gl,turf_uv).rg*2.-1.;
 vec2 dirt_n=texture(soil_nor_gl,soil_uv).rg*2.-1.;
 vec2 rock_n=texture(pavers_nor_gl,street_uv).rg*2.-1.;
 vec2 slope=(grass_n*turf_weight*.55+rock_n*stone_weight*.85+dirt_n*(1.-turf_weight-stone_weight)*.71)*vec2(-1.,1.);
 // Bind the broad catchment to the same sun as the fine surface normals.
 vec2 drainage=(basin_map.gb-.5)*1.16;
 slope+=breeze*(glint*.21+.27*(grain-.5))*turf_weight;
 slope+=drainage*(.96*turf_weight+.28*fork);
 slope=mix(slope,rock_n*vec2(-.67,.67),yard_cover);
 slope=mix(slope,dirt_n*.33,basin);
 slope*=1.-puddle*.87;
 vec2 dpdx=dFdx(p),dpdy=dFdy(p);
 vec3 stream=vec3(0.);
 float footprint=length(fwidth(p));
 float foam=0.;
 float current=.5;
 vec3 sky=vec3(0.);
 slope=clamp(slope,vec2(-.45),vec2(.45));
 if(wet>.0){
  vec4 flow;
  vec2 tilt=river_slope(noise_map,p,TIME,footprint,flow);
  slope=mix(slope,-tilt,wet);
  current=flow.x;
  float ripple=flow.y;
  float ford=flow.w;
  float gravel_bar=clamp(ford+.61*(n-.5)+.29*(grain-.5),0.,1.);
  float shallows=smoothstep(.38,2.39,shore+.31*(current-.5));
  // The bottom rises at both crossings. Red light dies away first in
  // the deeper run, leaving visible gravel in the margins.
  float depth=mix(1.42,.09,shallows)*(1.-.7*gravel_bar);
  vec2 bed=p*.51+tilt*min(depth,.73)*.67;
  vec3 gravel=textureGrad(soil_diff,bed,dpdx*.51,dpdy*.51).rgb;
  vec3 trans=exp(-depth*vec3(3.65,2.12,1.91));
  float caustic=clamp((flow.z-.39)*2.6,-.32,1.);
  vec3 stones=gravel*vec3(.86,.96,.81)*(1.+caustic);
  stream=mix(vec3(.035,.225,.241),stones,trans);
  stream+=vec3(.036,.129,.116)*(shallows+.42*gravel_bar)*(1.-trans);
  stream*=.91+.24*current+.16*(ripple-.5);
  // Froth gathers against irregular banks and breaks over the fords.
  float lip=shore+.26*(current-.5)+.12*(ripple-.5);
  float edge_foam=1.-smoothstep(.01,.094+.25*footprint,abs(lip-2.17));
  float bubbles=smoothstep(.41,.77,.63*ripple+.37*current);
  float rapid=smoothstep(.59,.84,.56*ripple+.44*flow.z);
  foam=clamp(edge_foam*(.12+.68*bubbles)+rapid*(.19+.68*ford)+.27*smoothstep(2.18,2.36,lip),0.,1.);
 }
 vec3 up=normalize(vec3(-slope.x,1.,-slope.y));
 NORMAL=mat3(VIEW_MATRIX)*up;
 vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
 float fresnel=water_reflectance(dot(NORMAL,VIEW));
 vec3 water=mix(stream*(1.-fresnel),vec3(.81,.894,.857),foam);
 ALBEDO=mix(land*(.93+.07*n),water,wet);
 EMISSION=vec3(.47,.58,.68)*puddle*fresnel*.56*(1.-wet);
 if(wet>.001){
  sky=sky_light(ray,1.35+smoothstep(.04,.36,footprint));
  float canopy=smoothstep(.19,.36,ray.y+.09*current);
  sky=mix(vec3(.142,.197,.15)+.119*current,sky,canopy);
  EMISSION+=wet*(stream*.085+(fresnel*sky+water_glint(ray,footprint))*(1.-foam));
 }
 ROUGHNESS=mix(.94-.28*damp_track-.10*strand-.38*puddle,.225+.55*foam,wet);
 SPECULAR=mix(.15,.35,wet);
}
