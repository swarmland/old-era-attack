shader_type spatial;
#include "res://water_light.gdshaderinc"
uniform sampler2D riverbed : repeat_enable,filter_linear_mipmap_anisotropic;
#include "res://swell.gdshaderinc"
#include "res://grassland.gdshaderinc"
#include "res://tracks.gdshaderinc"
#include "res://sky_light.gdshaderinc"
#include "res://citadel.gdshaderinc"
uniform sampler2D watershed : repeat_disable,filter_linear_mipmap;
uniform sampler2D trails : repeat_disable,filter_linear;
varying vec2 p;
uniform int burn_count;
uniform vec4 burn_heat;
uniform vec4 bowls;
uniform vec4 burns[4];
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
 vec2 warp=turf_warp(p,basin_map.gb,n);
 vec2 turf_uv=(p+warp)*.244;
 vec2 soil_uv=p*.285;
 // Let the courses settle unevenly over several metres. Both the
 // colour scan and its normal map follow this continuous displacement.
 vec2 street_uv=paving_uv(p,n,grain,basin_map.a,split);
 vec3 turf=texture(turf_diff,turf_uv).rgb;
 // Blender's 4.8 m patch carries leaf shadows down to the overhead mips.
 vec2 sward_uv=(p+warp)/4.8;
 vec3 tuft=min(texture(sward,sward_uv).rgb*vec3(2.32,2.22,2.47),vec3(.87));
 // Pasture, dry thatch and richer low patches on island scale.
 float wet_soil=smoothstep(.045,.96,basin_map.a+(grain-.5)*.31);
 vec3 stand=grassland(basin_map.a,n,grain);
 // A second, rotated cut of the bake breaks up repeating rosettes.
 vec2 cross_uv=mat2(vec2(.81,.59),vec2(-.59,.81))*sward_uv*1.43;
 vec3 thatch=texture(sward,cross_uv).rgb*vec3(2.57,2.28,2.12);
 float colony=smoothstep(.28,.67,.67*n+.33*split);
 float straw=.14+.49*stand.y+.29*colony;
 vec3 grass=mix(turf,mix(tuft,thatch,straw),.53+.29*stand.z);
 grass*=mix(vec3(.89,.92,.87),vec3(1.16,1.07,.91),colony);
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
 float verge_band;
 float shoulder=verge(dist,split,fine,dust,fork,verge_band);
 float turf_weight=shoulder*(1.-fork);
 // In this scan the mortar is darker than the stone faces. Trace a
 // shallow recess along the eye ray, keeping both maps registered.
 vec2 sx=dFdx(street_uv), sy=dFdy(street_uv);
 vec2 eye=CAMERA_POSITION_WORLD.xz-p;
 float relief=paving*(1.-smoothstep(5.,13.,length(eye)));
 float joint=0.;
 if(relief>.001 && textureSize(pavers_diff,0).x>=1024){
  vec2 ray=-eye/max(abs(CAMERA_POSITION_WORLD.y),.32*length(eye)+.001)*(.211*.039*relief);
  float previous=0.;
  for(int j=0;j<4;j++){
   float t=float(j)*.25;
   float lum=textureGrad(pavers_diff,street_uv+t*ray,sx,sy).g;
   float gap=1.-smoothstep(.32,.55,lum)-t;
   if(gap<=0.){
    joint=max(0.,t-.25*(-gap)/max(.0001,previous-gap));
    break;
   }
   previous=gap;
   joint=t+gap;
  }
  street_uv+=ray*joint;
 }
 vec3 stone=textureGrad(pavers_diff,street_uv,sx,sy).rgb*vec3(1.19,1.1,.97);
 stone*=1.-.22*joint*relief;
 // Let the worn edges follow individual cobbles where soil takes over.
 float face=smoothstep(.29,.57,stone.g);
 // Soil collects in the open joints and on the margins of the lane.
 // Wheel traffic scours the moss off the centre of each track.
 float seam=1.-face;
 float patina=smoothstep(.34,.68,.51*split+.28*grain+.21*n);
 float growth=patina*seam*(1.-wheel)*smoothstep(.22,1.9,q.y);
 // Rain pools across groups of blocks. Avoid mottling every single
 // block with the same high-frequency stains used in the crevices.
 float rain=smoothstep(.31,.71,.54*n+.31*grain+.15*split);
 float grit=clamp(dot(shingle,vec3(.29,.56,.15))-.46,-.28,.29);
 stone*=mix(vec3(.89,.86,.79),vec3(.68,.72,.76),rain)*(1.+.59*grit);
 stone+=vec3(.043,.031,.019)*face*(1.-rain);
 stone=mix(stone,earth*.68,seam*(.39+.31*dust));
 stone=mix(stone,grass*.65,growth*.61);
 stone*=1.-.21*seam-.29*wheel*grain;
 paving=clamp(paving+paving*(1.-paving)*2.5*(face-.52),0.,1.);
 float stone_weight=(1.-shoulder)*paving;
 vec3 soil=earth*(.91+.21*split-.28*track*fork)+.084*(dust-.5);
 vec3 land=grass*turf_weight+stone*stone_weight+soil*(1.-turf_weight-stone_weight);
 land=mix(land,earth*vec3(.64,.615,.56),wheel*(.19+.33*dust));
 land=mix(land,earth*vec3(.83,.89,.88),1.-smoothstep(2.25,3.04,shore));
 float yard_cover;
 vec3 inlay;
 land=courtyard(p,land,stone,yard_cover,inlay);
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
 // Loose road grit and lamp spill at both ends of the ford bridge.
 float apron=abs(q.x-4.71);
 float approach=(1.-smoothstep(.04,.78,apron+.47*(split-.5)))*(1.-smoothstep(2.23,3.04,q.y));
 land=mix(land,mix(earth*.76,stone*.85,face),approach*(.58+.38*grain));
 land*=1.-.29*approach*(1.-smoothstep(.06,.29,apron));
 vec2 lamp_gap=q-vec2(2.09,2.67);
 land+=vec3(.031,.018,.007)*max(0.,1.-dot(lamp_gap,lamp_gap)*.31);
 float waterline=1.-smoothstep(2.37,2.94,shore+.32*(split-.5));
 land*=mix(vec3(1.),vec3(.52,.62,.65),waterline);
 float damp_lip=1.-smoothstep(.015,.24,abs(shore-2.43+.085*(fine-.5)));
 land*=1.-.37*damp_lip;
 // Map the OpenGL tangent frame to the horizontal game plane.
 vec2 grass_n=texture(turf_nor_gl,turf_uv).rg*2.-1.;
 vec2 dirt_n=texture(soil_nor_gl,soil_uv).rg*2.-1.;
 vec2 rock_n=textureGrad(pavers_nor_gl,street_uv,sx,sy).rg*2.-1.;
 vec2 slope=(grass_n*turf_weight*.55+rock_n*stone_weight*1.07+dirt_n*(1.-turf_weight-stone_weight)*.71)*vec2(-1.,1.);
 // Bind the broad catchment to the same sun as the fine surface normals.
 vec2 drainage=(basin_map.gb-.5)*1.16;
 slope+=breeze*(glint*.21+.27*(grain-.5))*turf_weight;
 slope+=drainage*(.96*turf_weight+.28*fork);
 slope=mix(slope,rock_n*vec2(-.98,.98),yard_cover);
 slope=mix(slope,slope*.18+inlay.xy,inlay.z);
 slope=mix(slope,dirt_n*.33,basin);
 slope*=1.-puddle*.87;
 vec2 dpdx=dFdx(p),dpdy=dFdy(p);
 vec3 stream=vec3(0.);
 float footprint=length(fwidth(p));
 float foam=0.;
 float current=.5;
 vec3 sky=vec3(0.);
 float pressure=pressure_at(p)*(.68+.32*smoothstep(.23,.67,grain*.51+dust*.49));
 // Broken, flattened blades expose the damp soil and roughen its edges.
 land=mix(land,mix(earth,land,.31)*vec3(.46,.394,.273),pressure*(1.-stone_weight));
 slope+=pressure*(dirt_n*.58+vec2(.18,-.09));
 vec3 coals=vec3(0.);
 // The ash apron loses contrast from above as the rim becomes
 // subpixel. Compensate gradually without obscuring close turf.
 float aerial=smoothstep(7.,18.,CAMERA_POSITION_WORLD.y);
 // The substrate retains the original cobble joints and soil relief.
 for(int i=0;i<burn_count;i++){
  vec2 delta=p-burns[i].xy;
  float d=dot(delta,delta)*burns[i].z;
  if(d>1.96+1.28*aerial) continue;
  float envelope=1.-smoothstep(1.55,3.16,d);
  // Wind carries hot ash out past the crater. Keep the bowl centred
  // so its geometry still covers every hole in the meadow.
  vec2 radial=delta*sqrt(burns[i].z);
  float downwind=dot(radial,vec2(.85,.53));
  // Only a matching opaque bowl can open a patch of ground.
  if(bowls[i]>.5 && d<.1444){
   // The turf fills the hollow from the edges in. Keep the cut
   // inside the opaque floor even on the deepest eroded notch.
   float opening=smoothstep(.56,.99,burns[i].w);
   float erosion=clamp(.49*grain+.31*dust+.20*fine,0.,1.);
   // Fracture the opening while keeping it inside the bowl mesh.
   float cleft=sin(14.*radial.x+7.*radial.y)*sin(16.*radial.y-3.*radial.x);
   float tear=smoothstep(.26,.72,.63*erosion+.37*fine+.22*cleft-.28*stone_weight*seam);
   if(d<mix(.064,.1444,tear)*opening) discard;
  }
  float angle=atan(delta.y,delta.x+.00001);
  float streak=sin(11.*angle+1.9*sin(5.*angle)+4.31*grain+2.7*dust);
  float cuts=smoothstep(.38,.98,streak)*smoothstep(.04,.53,d);
  d+=.38*(grain-.5)+.26*(dust-.5)-.12*cuts+.095*sin(7.*angle)*smoothstep(.1,.54,d);
  float lip=1.-smoothstep(.015,.14,abs(d-.51));
  if(burns[i].w>0.){
   // Hot fissures split the centre before the outer clods cool. Keep
   // the light broken up by the underlying surface at command scale.
   float split=abs(sin(8.*angle+6.*grain+2.3*dust+3.*d));
   float veins=(1.-smoothstep(.12,.38,split))*smoothstep(.0,.18,d)*(1.-smoothstep(.29,.65,d));
   float sparks=smoothstep(.34,.63,grain+.28*streak);
   float glow=(lip*.14+veins*.35)*sparks;
   coals+=vec3(1.48,.416,.038)*glow*burn_heat[i];
  }
  float weight=abs(burns[i].w)*(.72+.27*grain)*(1.-smoothstep(.04,1.39,d));
  vec3 soot=land*vec3(.19,.18,.19)+vec3(.067,.068,.075)*fine;
  // Light ash on the displaced soil, dark recesses below its rim.
  float ash=lip*smoothstep(.28,.69,grain+.25*dust);
  soot*=.59+.65*lip+.29*cuts;
  // Shade the exposed inner slope even when the small clods are subpixel.
  float face=dot(radial,vec2(-.76,-.65));
  float hollow=1.-smoothstep(.16,.42,d);
  soot+=earth*(.26+.25*face)*smoothstep(.03,.34,d);
  soot*=1.-.51*hollow;
  float cooled=1.-burn_heat[i];
  float flakes=smoothstep(.35,.76,grain*.6+dust*.4);
  soot+=ash*vec3(.101,.089,.075)+cooled*flakes*vec3(.087,.083,.078);
  // The exposed floor loses the original turf colour even after the
  // light dies. Cooler ash catches on raised flakes of earth.
  float bed=1.-smoothstep(.14,.49,d);
  float burnt=1.-smoothstep(.49,1.86,d-.28*cuts);
  vec3 mineral=mix(vec3(.118,.097,.082),vec3(.298,.266,.226),flakes);
  mineral*=.71+.36*fine+.31*face;
  soot=mix(soot,mineral,bed);
  if(burns[i].w>0.){
   weight=max(weight,burns[i].w*max(bed,burnt*(.82+.18*grain)));
   float apron=1.-smoothstep(.28,1.19,d);
   soot=mix(soot,earth*vec3(.29,.23,.19),apron*.54);
   slope=mix(slope,dirt_n*.9,burns[i].w*bed);
   // Cracks radiate across surviving pavement, with the open seams
   // trapping soot and the broken stone catching a narrow highlight.
   if(bowls[i]>.5){
    float reach=length(radial);
    float stone_mask=max(stone_weight,yard_cover);
    float ragged=reach+.33*(grain-.5)+.21*(fine-.5)-.09*cuts-.11*stone_weight*seam;
    float falloff=smoothstep(.47,1.26,ragged);
    weight*=1.-falloff*(.29+.22*stone_mask);
    if(stone_mask>.01){
     float sector=angle*1.4323945+.19*sin(angle*5.)+.13*grain;
     float fault=abs(fract(sector+.18*abs(fract(reach*4.+grain)-.5)+.044*dust)-.5);
     float width=clamp(.023+.56*footprint,.023,.059);
     float lip_edge=1.-smoothstep(width,2.8*width,fault);
     float line=1.-smoothstep(.002,width,fault);
     float split_mask=stone_mask*burns[i].w*smoothstep(.38,.62,reach)*(1.-smoothstep(.74,1.39,ragged));
     land+=vec3(.216,.18,.127)*lip_edge*split_mask;
     land*=1.-.71*split_mask*line;
     slope+=radial.yx*vec2(1.,-1.)*split_mask*(lip_edge-line)*.51;
     soot=mix(soot,land*vec3(.41,.376,.344),stone_mask*smoothstep(.43,.81,reach));
    }
   }
   if(bowls[i]>.5 && aerial>0.){
    float plume=smoothstep(.12,1.25,downwind);
    float broken=d-.56*plume-.21*cuts+.72*(grain-.5)+.36*(fine-.5);
    float fallout=envelope*(1.-smoothstep(.64,2.28,broken));
    // Let surface colour and joints show through the outer ash.
    float cover=fallout*aerial*burns[i].w*(.45+.34*flakes);
    float edge=smoothstep(.74,1.7,broken);
    vec3 residue=land*mix(vec3(.33,.29,.26),vec3(.66,.62,.57),edge);
    residue+=vec3(.11,.105,.098)*edge*grain;
    // At command distance a single hot fragment is smaller than a
    // pixel. Integrate groups of coals along broken edges of the cut.
    float radius_sq=dot(radial,radial);
    float shelf=smoothstep(.14,.29,radius_sq)*(1.-smoothstep(.53,1.47,broken));
    // Narrow veins branch onto the broken ground between clods.
    // Warp in world space to avoid a circular outline on the grass.
    float fissure=abs(streak+.34*(grain-.5)+.42*(dust-.5));
    float channel=1.-smoothstep(.058,.33,fissure);
    float pockets=smoothstep(.35,.62,.31*grain+.38*fine+.31*dust);
    // Keep a dark middle between the hot seams. Concentrate the
    // exposed coals on torn edges rather than outlining the blast.
    float exposed=shelf*(.04+.96*pockets)*aerial*burn_heat[i];
    float basin=1.-smoothstep(.24,.82,broken);
    float rim_height=broken+.13*streak-.14*flakes;
    float ridge=1.-smoothstep(.04,.34,abs(rim_height-.81));
    float sunlight=clamp(.48+.64*face,0.,1.);
    float ledge=ridge*(.21+.79*flakes);
    residue*=1.-.43*basin;
    residue+=vec3(.32,.254,.166)*ledge*sunlight;
    residue*=1.-.51*ridge*(1.-sunlight);
    cover=max(cover,fallout*burns[i].w*aerial*(.85*basin+.45*ridge));
    coals+=vec3(1.42,.34,.021)*exposed*(.022+.978*channel);
    // A few deep pockets remain hot between the broken shelves.
    // Cool them with the substrate, independent of camera motion.
    float seam_heat=1.-smoothstep(.016,.109,abs(broken-.62));
    coals+=vec3(.93,.197,.014)*seam_heat*exposed;
    float spray=cuts*smoothstep(.43,.9,radius_sq)*(1.-smoothstep(1.07,2.28,broken));
    residue*=1.-.57*spray;
    residue+=vec3(.19,.148,.09)*spray*flakes;
    // Dry ash collects in short ridges beyond the hot edge.
    float chalk=smoothstep(.45,.86,flakes+.19*grain)*edge;
    residue+=vec3(.26,.243,.205)*chalk;
    land=mix(land,residue,cover);
    soot=mix(soot,residue,cover*smoothstep(.38,.96,d));
    soot*=1.-.44*basin*aerial;
    // Roll the bank normal across the lip to catch the low sun.
    slope+=radial*ledge*clamp((rim_height-.81)*5.,-.86,.86)*aerial*burns[i].w;
   }
  }
  land=mix(land,burns[i].w<0.?land*.46+vec3(.32,.4,.44):soot,weight);
  slope+=weight*(dirt_n*.58+radial*(.98*hollow-.42*lip));
 }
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
  float depth=mix(.72+.62*n,.085,shallows)*(1.-.7*gravel_bar);
  vec3 incident=mat3(INV_VIEW_MATRIX)*(-VIEW);
  vec2 bed=(p+bed_offset(incident,tilt,min(depth,.72)))*.41;
  vec3 gravel=textureGrad(riverbed,bed,dpdx*.41,dpdy*.41).rgb;
  float path=depth*inversesqrt(.4375+.5625*incident.y*incident.y);
  vec3 trans=exp(-path*vec3(2.28,1.41,1.17));
  float caustic=clamp((flow.z-.39)*2.6,-.32,1.);
  vec3 stones=gravel*vec3(1.12,1.29,1.19)*(1.+caustic*.75);
  vec3 deep=mix(vec3(.061,.134,.127),vec3(.12,.224,.177),smoothstep(.24,.78,n));
  stream=mix(deep,stones,trans);
  stream+=vec3(.057,.091,.066)*(shallows+.42*gravel_bar)*(1.-trans);
  stream*=(.91+.24*current+.16*(ripple-.5))*(1.-.45*damp_lip);
  stream+=vec3(.036,.028,.021)*max(0.,1.-dot(lamp_gap,lamp_gap)*.5)*(.42+.73*current);
  // Froth gathers against irregular banks and breaks over the fords.
  // Fine foam caught downstream of obstructions traces the current
  // across the broader water even when individual waves are subpixel.
  vec2 channel=vec2(p.x-1.45*sin(.24*p.y),p.y+TIME*.61);
  vec2 froth_uv=channel*vec2(.88,.15)+vec2(.12*current,.08*ripple);
  float raft=textureGrad(noise_map,froth_uv,dpdx*vec2(.88,.15),dpdy*vec2(.88,.15)).r;
  float streaks=smoothstep(.61,.83,raft+.27*(ripple-.5))*(1.-smoothstep(1.42,2.2,shore));
  float chute=1.-smoothstep(.8,4.7,abs(abs(p.y+3.36)-15.));
  float lip=shore+.39*(current-.5)+.18*(ripple-.5)+.21*(raft-.5);
  float edge_foam=1.-smoothstep(.01,.143+.34*footprint,abs(lip-2.17));
  float eddy=sin(31.*shore+4.2*TIME+3.4*current+2.*n);
  edge_foam+=smoothstep(1.57,2.2,lip)*smoothstep(.54,.94,eddy)*.39;
  float bubbles=smoothstep(.41,.77,.63*ripple+.37*current);
  float rapid=smoothstep(.59,.84,.56*ripple+.44*flow.z);
  // The unbroken bank is quiet. Foam collects in pockets and
  // shear lines below the crossing stones.
  float pockets=smoothstep(.39,.71,.42*grain+.58*current);
  // Backwaters collect fragments of foam. Leave open gaps between
  // them, especially away from the stones at a crossing.
  // A bank covers only a few pixels from above. Integrate the
  // patches into a brighter fringe before they disappear entirely.
  float overhead=PROJECTION_MATRIX[3][3];
  float froth=max(ford,smoothstep(.35,.67,raft+.47*(grain-.5)));
  edge_foam*=mix(.16+.91*overhead,1.+.42*overhead,froth);
  streaks*=1.+.56*overhead*chute;
  stream+=vec3(.083,.094,.071)*overhead*shallows*(1.-damp_lip);
  foam=clamp(streaks*(.14+.47*chute)*(.47+bubbles)+edge_foam*pockets*(.08+.62*bubbles)+rapid*(.035+.66*ford*smoothstep(.28,.66,current)),0.,1.);
 }
 vec3 up=normalize(vec3(-slope.x,1.,-slope.y));
 NORMAL=mat3(VIEW_MATRIX)*up;
 vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
 float mu=dot(NORMAL,VIEW);
 float fresnel=mix(water_reflectance(mu),inland_reflection(mu),wet);
 vec3 water=mix(stream*(1.-fresnel),vec3(.81,.894,.857),foam);
 ALBEDO=mix(land*(.93+.07*n),water,wet);
 EMISSION=coals+vec3(.47,.58,.68)*puddle*fresnel*.56*(1.-wet);
 if(wet>.001){
  sky=sky_light(ray,1.35+smoothstep(.04,.36,footprint));
  float canopy=smoothstep(.046,.23,ray.y+.1*(current-.5));
  sky=mix(vec3(.142,.197,.15)+.119*current,sky,canopy);
  // Only facets facing the bright horizon pick up its soft sheen.
  // Let the gravel show through downward views of the same waves.
  float sheen=1.-smoothstep(.13,.62,ray.y);
  // Preserve the channel colour under the bright sky between
  // trees. Give shallow facets a cooler, clearer specular response.
  sky*=vec3(.79,.93,.97)*(.77+.31*sheen);
  // Keep the channel readable as the command camera averages
  // the shallow gravel and the deeper run into fewer pixels.
  float wide=smoothstep(.019,.058,footprint)*smoothstep(.47,.73,mu);
  sky*=1.-.38*wide;
  EMISSION+=wet*wide*vec3(.0,.031,.012)*(1.-foam);
  EMISSION+=wet*(stream*.145+(fresnel*sky+water_glint(ray,footprint))*(1.-foam));
 }
 float polish=max(yard_cover,stone_weight)*face*(.12+.23*rain+.13*wheel);
 ROUGHNESS=mix(max(.21,.94-polish-.28*damp_track-.10*strand-.38*puddle),.225+.55*foam,wet);
 SPECULAR=mix(.15,.35,wet);
}
