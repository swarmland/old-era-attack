// Sample the underlying terrain at its original world coordinates.
// The moving ground carries its tracks and stretches apart on steep grades.
uniform sampler2D turf_nor_gl : repeat_enable, filter_linear_mipmap;
uniform sampler2D soil_diff : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D pavers_diff : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D trails : repeat_disable,filter_linear;
uniform sampler2D sward : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D watershed : repeat_disable,filter_linear_mipmap;
uniform vec2 city_offset;
uniform sampler2D pavers_nor_gl : repeat_enable,filter_linear_mipmap;
uniform sampler2D soil_nor_gl : repeat_enable,filter_linear_mipmap;
#include "res://render/shaders/grassland.gdshaderinc"

vec3 lifted_ground(vec2 p,vec2 offset,vec3 cliff,vec3 axis,float apron,float debris,float fault,out float paving,inout vec3 normal){
 vec2 q=abs(p);
 vec2 atlas=p/vec2(textureSize(trails,0))+.5;
 vec4 basin=texture(watershed,atlas);
 float trail_dist=4.*(1.-texture(trails,atlas).r);
 float n=texture(noise_map,p*.045).r;
 float grain=texture(noise_map,p*.34).r;
 float tuft_noise=texture(noise_map,p*.54+vec2(.22,.24)).r;
 float edge=(n-.5)*1.7+(grain-.5)*.57;
 float city=length((p-(vec2(86.,0.)-city_offset)*sign(p.x))*vec2(1.,.87))-9.5;
 float dist=min(max(q.y-2.65,q.x-88.),city)+edge;
 float road=1.-smoothstep(-.95,.12,min(city+edge,dist+1.35+1.7*(n-.5)));
 float trail=abs(q.y-15.*(1.-smoothstep(9.,69.,q.x)));
 float fork=(1.-smoothstep(1.28,1.81,trail+edge*.49))*(1.-smoothstep(65.,69.,q.x));
 fork=max(fork,1.-smoothstep(1.58,2.35,trail_dist+edge*.86+.23*(tuft_noise-.5)));
 vec2 course=p+offset;
 // Keep the same course across the torn sections of the road. The
 // inner and outer rock projections separate at the fault, so using
 // their displacement for paving would shear the rows of stones.
 vec2 street=paving_uv(p,n,grain,basin.a,tuft_noise);
 vec3 stone=texture(pavers_diff,street).rgb*vec3(1.19,1.1,.97);
 vec3 soil=texture(soil_diff,course*.285).rgb*vec3(1.28,1.12,.97);
 vec3 stand=grassland(basin.a,n,grain);
 vec2 warped=p+turf_warp(p,basin.gb,n);
 // Keep the field's two scales of thatch registered across the toe.
 vec2 turf_uv=warped/4.8;
 vec3 tuft=min(texture(sward,turf_uv).rgb*vec3(2.32,2.22,2.47),vec3(.87));
 vec3 straw=texture(sward,mat2(vec2(.81,.59),vec2(-.59,.81))*turf_uv*1.43).rgb*vec3(2.57,2.28,2.12);
 float colony=smoothstep(.28,.67,.67*n+.33*tuft_noise);
 vec3 grass=mix(texture(turf_diff,warped*.244).rgb,mix(tuft,straw,.14+.49*stand.y+.29*colony),.53+.29*stand.z);
 grass*=mix(vec3(.89,.92,.87),vec3(1.16,1.07,.91),colony);
 vec3 dye=mix(vec3(.70,.825,.65),vec3(.55,.719,.683),stand.x);
 grass*=mix(dye,vec3(1.065,.952,.787),stand.y)*mix(.86,1.12,stand.z);
 float verge_band;
 float shoulder=verge(dist,tuft_noise,texture(noise_map,p*1.2).r,texture(noise_map,p*3.3).r,fork,verge_band);
 float bare=1.-shoulder*(1.-fork);
 road*=1.-shoulder;
 // Only level shelves can carry intact paving. Replace stretched courses
 // on the steep apron with gravel before blending into the rock face.
 float separation=smoothstep(.018,.116,length(offset)+.062*(grain-.5));
 float breakup=smoothstep(.017,.108,1.-axis.y+.046*(debris-.5));
 // Leave broken runs of paving at the lower edge. Make the road
 // disappear in patches of rubble instead of at a fixed contour.
 float toe=apron*road*smoothstep(.31,.7,.48*grain+.38*debris+.14*n);
 // Pavers fracture on uplift. Only the outer skirt stays joined
 // to the road. A narrow bench near the crest used to carry a
 // disconnected square of paving when the summit crossed the road.
 float loose=max(1.-apron,max(breakup,separation*(1.-apron))*(1.-.81*toe));
 float intact=road*(1.-loose);
 // The road breaks into a fan of gravel at the foot of the uplift.
 // Keep the displaced stone courses off the rising face.
 float scree=road*smoothstep(.18,.72,apron+.34*(debris-.5))*(1.-apron);
 vec3 gravel=mix(soil*.87,cliff,.26+.47*grain);
 vec3 land=mix(mix(grass,soil,bare),mix(stone,gravel,loose),road);
 land=mix(land,soil*vec3(1.24,1.17,1.11),scree);
 // The blocks that survive on the bank are stained by the same earth
 // as the lane. Retain the mortar relief even on the broken sections.
 float joint=1.-smoothstep(.34,.61,stone.g);
 float patina=smoothstep(.34,.68,.51*tuft_noise+.28*grain+.21*n);
 vec3 blocks=stone*mix(vec3(.69,.64,.57),vec3(1.04,1.06,1.08),patina);
 blocks=mix(blocks,soil*.68,joint*(.21+.43*grain));
 blocks*=1.-.29*joint;
 land=mix(land,blocks,intact);
 // Vertical cuts expose bedrock behind lighter loose soil.
 float grade=1.-axis.y;
 float split=grade+.15*(grain-.5)+.23*(debris-.5);
 // Keep courses of paving on level shelves. Break whole sections
 // away along the strata instead of dissolving the road at the toe.
 float fracture=split+.18*(n-.5);
 float edge_grade=mix(.12,.074,road);
 // Retain islands of sod where root mats hold the shallow shoulders.
 // Vary the edge with the local rock grain so a contour never forms a ring.
 float root=grain*.47+n*.21+debris*.32;
 float shelf=grade+.26*(.51-root);
 float cliff_weight=smoothstep(.094,.27,shelf);
 float exposed=max(cliff_weight,max(fault,smoothstep(edge_grade,edge_grade+.059,fracture)));
 // Quiet shelves retain the old turf. Continuous inclined faces use
 // the three-plane stone projection instead of the flat road sampler.
 float escarpment=smoothstep(.052,.173,grade+.042*(grain-.5));
 // Turf tears along root boundaries. Vary the angle of failure by
 // patch so banks of sod survive between runs of crumbling rock.
 float roots=texture(noise_map,p*.17+vec2(.37,.25)).r;
 float hold=.49*roots+.27*grain+.24*tuft_noise;
 // Let fingers of turf follow sheltered slopes beyond the toe.
 float shelter=smoothstep(.31,.69,.61*n+.39*roots);
 float tear=grade+.54*(.5-hold)+.21*(.5-debris)+.14*fault-.09*apron*shelter;
 float intact_sod=1.-smoothstep(.135,.239,tear);
 float sod=intact_sod*(1.-bare)*smoothstep(.02,.12,grade+.08*(1.-apron));
 float cut=max(escarpment,max(road*breakup*.72,(1.-apron)*exposed))*(1.-.76*toe)*(1.-.69*scree);
 // The base has little elevation but can still have a steep normal.
 // Continue meadow sod into that band in irregular tongues.
 float meadow=apron*smoothstep(.17,.8,hold+.28*tuft_noise+.24*(debris-.5));
 cut*=(1.-sod)*(1.-meadow*(1.-bare));
 // Expose a dark strip of soil under the ragged edge of the sod.
 land=mix(land,soil*vec3(.61,.49,.37),3.8*sod*(1.-intact_sod));
 // Preserve the relief in the mortar at the join. A sheared stone
 // breaks back to gravel before it can stretch into a vertical slab.
 vec2 paving_normal=texture(pavers_nor_gl,street).rg*2.-1.;
 vec2 earth_normal=texture(soil_nor_gl,course*.285).rg*2.-1.;
 // The earth carries broken lengths of road up the low bank.
 // The last exposed courses disappear under soil at uneven heights.
 float erosion=.46*debris+.33*grain+.21*tuft_noise+.065*joint+.22*grade;
 float edge_hold=smoothstep(.51,.92,apron+.69*(.57-debris)+.39*(grain-.5));
 // Leave tongues of broken masonry instead of a road ending in a
 // straight cut. Keep the pavers registered with the neighbouring lane
 // and let the mortar fail first on steep, exposed sections.
 float fingers=smoothstep(.29,.67,.62*grain+.38*roots);
 float rubble_edge=smoothstep(.04,.41,apron+.32*(fingers-.52)+.21*(debris-.5));
 float salvage=rubble_edge*smoothstep(.31,.67,fingers-.34*joint-.87*grade);
 float surviving=max(salvage,(1.-smoothstep(.58,.78,erosion))*edge_hold);
 float remnants=road*loose*surviving*(1.-.85*fault);
 paving=remnants+intact;
 vec2 sod_normal=texture(turf_nor_gl,warped*.244).rg*2.-1.;
 vec2 tilt=mix(.55*sod_normal,.71*earth_normal,bare);
 tilt=mix(tilt,1.07*paving_normal,max(intact,remnants));
 tilt+=(basin.gb-.5)*vec2(-1.16,1.16)*(.96*(1.-bare)+.28*fork);
 vec3 up=normalize(mix(axis,vec3(0.,1.,0.),apron));
 vec3 tangent=normalize(vec3(up.y,-up.x,0.));
 vec3 ground_normal=normalize(up+tangent*tilt.x+cross(up,tangent)*tilt.y);
 normal=normalize(mix(ground_normal,normal,cut));
 float cloud=texture(noise_map,p*.009+TIME*vec2(.003,.001)).r;
 land*=mix(vec3(.77,.84,.91),vec3(1.,1.,.97),smoothstep(.21,.62,cloud))*(.93+.07*n);
 float moss=smoothstep(.42,.65,root+.11*(cliff.g-.38));
 moss*=1.-smoothstep(.22,.46,grade);
 vec3 lichen=mix(vec3(.24,.225,.122),grass*.84,grain);
 cliff=mix(cliff,lichen,moss*(.84-.41*road));
 float chips=smoothstep(.18,.41,fracture+.19*(grain-.5));
 vec3 torn=mix(soil*vec3(.85,.76,.63),cliff,max(escarpment,max(cliff_weight,chips)));
 vec3 surface=mix(land,torn,cut);
 normal=normalize(mix(normal,ground_normal,remnants));
 blocks*=mix(vec3(.95,.87,.79),vec3(.99,.97,.93),apron);
 return mix(surface,blocks,remnants)*(1.-.46*fault*fault);
}
