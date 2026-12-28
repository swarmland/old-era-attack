shader_type spatial;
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
 float wild=smoothstep(.05,.97,.46*(1.-wet_soil)+.33*noise(p*.0047)+.21*n);
 vec3 grass=mix(turf,tuft,.48+.22*wet_soil)*mix(vec3(.50,.736,.70),vec3(.956,.883,.758),wild);
 grass=mix(grass,texture(soil_diff,soil_uv*1.09).rgb*.78,smoothstep(.56,.77,split*.42+n*.29+wild*.29)*.38);
 float cushion=smoothstep(.19,.79,.32*n+.68*noise(p*.0127));
 grass*=mix(vec3(.84,.87,.83),vec3(1.11,1.115,1.05),cushion);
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
 float ford=1.-smoothstep(2.9,3.35,abs(q.y-15.));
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
 slope+=drainage*(.96*turf_weight+.28*fork);
 slope=mix(slope,rock_n*vec2(-.67,.67),yard_cover);
 slope=mix(slope,dirt_n*.33,basin);
 slope*=1.-puddle*.87;
 vec2 dpdx=dFdx(p),dpdy=dFdy(p);
 vec3 stream=vec3(0.);
 float ripple=.5,drift=.5;
 slope=clamp(slope,vec2(-.45),vec2(.45));
 if(wet>.0){
  ripple=textureGrad(noise_map,vec2(p.x*.18,p.y*.46+TIME*.16),dpdx*vec2(.18,.46),dpdy*vec2(.18,.46)).r;
  drift=textureGrad(noise_map,vec2(p.x*.41+sin(p.y*.88)*.075,p.y*.17+TIME*.077),dpdx*vec2(.41,.17),dpdy*vec2(.41,.17)).r;
  float eddy=textureGrad(noise_map,p*vec2(.85,1.7)+vec2(drift*.34,TIME*.41),dpdx*vec2(.85,1.7),dpdy*vec2(.85,1.7)).r;
  float foam=smoothstep(.64,.83,ripple*.42+drift*.35+eddy*.23)*(ford*.6+.4);
  float bend=shore+.22*(drift-.5)+.07*sin(p.y*4.+TIME*1.8);
  float lace=1.-smoothstep(.01,.076,abs(bend-2.08+.1*sin(4.*TIME+drift*7.)));
  float light=pow(max(0.,1.-abs(drift-ripple)*6.),5.);
  stream=mix(vec3(.035,.205,.239),vec3(.157,.465,.389),smoothstep(.4,2.42,shore));
  stream=mix(stream,vec3(.31,.59,.52),ford*.32)+.08*(ripple-.5);
  stream=mix(stream,vec3(.87,1.,.92),min(1.,foam*.54+smoothstep(2.12,2.33,bend)*.43+lace*(.12+eddy*.62)+light*.085));
  // The shelf of wet gravel remains visible through the shallows.
  vec2 shift=vec2(drift-.5,ripple-.5)*.071;
  vec3 gravel=textureGrad(soil_diff,p*.47+shift,dpdx*.47,dpdy*.47).rgb*vec3(.66,.93,.91);
  float shelf=smoothstep(.52,2.31,shore);
  stream=mix(stream,gravel*(.8+.25*eddy)+light*.16,shelf*.66);
  stream+=vec3(.22,.31,.23)*smoothstep(.71,.92,eddy)*shelf;
  vec2 waves=vec2(ripple+drift-1.,drift-ripple)*vec2(.19,.26);
  waves.x+=(eddy-.5)*.055;
  waves.y+=.047*sin(p.y*12.+TIME*2.7+ripple*4.);
  slope=mix(slope,waves,wet);
 }
 vec3 up=normalize(vec3(-slope.x,1.,-slope.y));
 NORMAL=mat3(VIEW_MATRIX)*up;
 vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
 float fresnel=.135+.78*pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 vec3 sky=vec3(0.);
 if(wet>.001){
  sky=sky_light(ray,1.6);
  float canopy=smoothstep(.19,.36,ray.y+.09*drift);
  sky=mix(vec3(.142,.197,.15)+.119*ripple,sky,canopy);
  sky+=vec3(1.,.85,.59)*pow(max(0.,dot(ray,normalize(vec3(-.67,.485,.562)))),185.)*1.4;
 }

 ALBEDO=mix(land*(.93+.07*n),stream*(1.-fresnel),wet);
 EMISSION=wet*(stream*.06+fresnel*sky)+vec3(.47,.58,.68)*puddle*fresnel*.56*(1.-wet);
 ROUGHNESS=mix(.94-.28*damp_track-.10*strand-.38*puddle,.29,wet);
 SPECULAR=mix(.15,.46,wet);
}
